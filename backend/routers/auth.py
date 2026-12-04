import secrets

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Request, status
from psycopg import errors

from access import log_access
from db import DB, DBSession
from deps import get_current_user, require_roles
from mailer import send_email
from schemas import (
    ChangeEmailRequest,
    ChangePhoneRequest,
    ConfirmEmailChange,
    ForgotPasswordRequest,
    LoginRequest,
    PreferencesIn,
    RegisterRequest,
    ResendVerificationRequest,
    ResetPasswordRequest,
    TokenResponse,
    UserOut,
    VerifyEmailRequest,
)
from security import create_access_token, hash_password, verify_password

router = APIRouter(prefix="/auth", tags=["Auth"])

MAX_FAILED_ATTEMPTS = 5
LOCK_MINUTES = 15

# Forgot password
RESET_CODE_MINUTES = 15     # a code works for this long
RESET_MAX_ATTEMPTS = 5      # wrong codes before it stops working
RESET_RESEND_SECONDS = 60   # at most one new code per minute

# Email verification on signup
VERIFY_CODE_MINUTES = 10
VERIFY_MAX_ATTEMPTS = 5
VERIFY_RESEND_SECONDS = 60

# The app looks for this exact text to open the "enter your code" screen.
NOT_VERIFIED = "Please verify your email first. Enter the code we sent to it"


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest, conn: DBSession, background: BackgroundTasks):
    """FR-01. With an email, the account starts unverified and a 6-digit
    code is emailed; login works only after POST /auth/verify-email.
    A phone-only account is usable at once (there is no SMS service)."""
    try:
        user = conn.execute(
            """
            INSERT INTO users (full_name, email, phone, password_hash, role, email_verified)
            VALUES (%s, %s, %s, %s, %s, %s)
            RETURNING id, full_name, email, phone, role,
                      preferred_language, text_scale, created_at, email_verified
            """,
            (
                data.full_name.strip(),
                data.email,
                data.phone,
                hash_password(data.password),
                data.role,
                data.email is None,
            ),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email or phone already exists",
        )
    if data.email:
        send_verification_code(conn, user, background)
    return user


@router.post("/login", response_model=TokenResponse)
def login(data: LoginRequest, conn: DBSession):
    identifier = data.identifier.strip()
    user = conn.execute(
        """
        SELECT id, full_name, email, phone, role, password_hash, is_active,
               locked_until > now() AS is_locked, email_verified,
               preferred_language, text_scale, created_at
        FROM users
        WHERE lower(email) = lower(%s) OR phone = %s
        """,
        (identifier, identifier),
    ).fetchone()

    invalid = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Incorrect email/phone or password",
    )

    if user is None:
        raise invalid
    if not user["is_active"]:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "This account has been deactivated")
    if user["is_locked"]:
        raise HTTPException(
            status.HTTP_423_LOCKED,
            "Too many failed attempts. Please try again later.",
        )

    if not verify_password(data.password, user["password_hash"]):
        result = conn.execute(
            """
            UPDATE users
            SET failed_login_attempts = CASE
                    WHEN failed_login_attempts + 1 >= %s THEN 0
                    ELSE failed_login_attempts + 1
                END,
                locked_until = CASE
                    WHEN failed_login_attempts + 1 >= %s
                        THEN now() + make_interval(mins => %s)
                    ELSE locked_until
                END
            WHERE id = %s
            RETURNING locked_until > now() AS now_locked
            """,
            (MAX_FAILED_ATTEMPTS, MAX_FAILED_ATTEMPTS, LOCK_MINUTES, user["id"]),
        ).fetchone()
        conn.commit()

        if result["now_locked"]:
            raise HTTPException(
                status.HTTP_423_LOCKED,
                f"Too many failed attempts. Account locked for {LOCK_MINUTES} minutes.",
            )
        raise invalid

    # Checked only after the password, so this says nothing to someone who
    # does not know it.
    if not user["email_verified"]:
        raise HTTPException(status.HTTP_403_FORBIDDEN, NOT_VERIFIED)

    conn.execute(
        "UPDATE users SET failed_login_attempts = 0, locked_until = NULL WHERE id = %s",
        (user["id"],),
    )
    token = create_access_token(user["id"], user["role"])
    return {"access_token": token, "token_type": "bearer", "user": user}


@router.get("/me", response_model=UserOut)
def me(user: dict = Depends(get_current_user)):
    return user


@router.put("/me/preferences", response_model=UserOut)
def update_preferences(
    conn: DBSession,
    data: PreferencesIn,
    user: dict = Depends(get_current_user),
):
    """NFR-13, NFR-14: saves the language and text size on the account, so
    they follow the user to any phone or browser they log in on. Any role
    may change their own. Not written to access_logs: it is not about a
    patient record."""
    return conn.execute(
        """
        UPDATE users SET preferred_language = %s, text_scale = %s
        WHERE id = %s
        RETURNING id, full_name, email, phone, role,
                  preferred_language, text_scale, created_at
        """,
        (data.preferred_language, round(data.text_scale, 2), user["id"]),
    ).fetchone()


# ---------------- forgot password (email code) ----------------

FORGOT_REPLY = {
    "message": "If an account with this email exists, we have sent a "
               "6-digit code to it. It is valid for 15 minutes."
}


@router.post("/forgot-password")
def forgot_password(
    conn: DBSession,
    data: ForgotPasswordRequest,
    background: BackgroundTasks,
):
    """Send a 6-digit code to the account's email.

    The reply is the same whether or not the email has an account, so this
    page cannot be used to find out who is registered. The email is sent
    after the reply (BackgroundTasks), so the reply time does not give it
    away either."""
    user = conn.execute(
        """
        SELECT id, full_name, email FROM users
        WHERE lower(email) = lower(%s) AND is_active
        """,
        (data.email,),
    ).fetchone()
    if user is None:
        return FORGOT_REPLY

    # At most one code per minute per account, so nobody can flood an inbox.
    recent = conn.execute(
        """
        SELECT 1 FROM password_resets
        WHERE user_id = %s
          AND created_at > now() - make_interval(secs => %s)
        """,
        (user["id"], RESET_RESEND_SECONDS),
    ).fetchone()
    if recent:
        return FORGOT_REPLY

    # secrets (not random) gives codes that cannot be predicted.
    code = f"{secrets.randbelow(1_000_000):06d}"

    # Only the newest code works: older unused ones are closed.
    conn.execute(
        "UPDATE password_resets SET used_at = now() WHERE user_id = %s AND used_at IS NULL",
        (user["id"],),
    )
    conn.execute(
        """
        INSERT INTO password_resets (user_id, code_hash, expires_at)
        VALUES (%s, %s, now() + make_interval(mins => %s))
        """,
        (user["id"], hash_password(code), RESET_CODE_MINUTES),
    )

    background.add_task(
        send_email,
        user["email"],
        "Your Patient Tracker password reset code",
        f"Hello {user['full_name']},\n\n"
        f"Your code to reset your password is: {code}\n\n"
        f"It is valid for {RESET_CODE_MINUTES} minutes. If you did not ask "
        f"for this, ignore this email; your password stays the same.\n\n"
        f"Patient Tracker",
    )
    return FORGOT_REPLY


@router.post("/reset-password")
def reset_password(conn: DBSession, data: ResetPasswordRequest, request: Request):
    """Check the code and set the new password. Also unlocks an account
    that was locked after too many failed logins (FR-03)."""
    invalid = HTTPException(
        status.HTTP_400_BAD_REQUEST,
        "The code is wrong or has expired. Request a new code.",
    )

    reset = conn.execute(
        """
        SELECT r.id, r.user_id, r.code_hash, r.attempts
        FROM password_resets r
        JOIN users u ON u.id = r.user_id
        WHERE lower(u.email) = lower(%s) AND u.is_active
          AND r.used_at IS NULL AND r.expires_at > now()
        ORDER BY r.created_at DESC
        LIMIT 1
        """,
        (data.email,),
    ).fetchone()
    if reset is None or reset["attempts"] >= RESET_MAX_ATTEMPTS:
        raise invalid

    if not verify_password(data.code, reset["code_hash"]):
        conn.execute(
            "UPDATE password_resets SET attempts = attempts + 1 WHERE id = %s",
            (reset["id"],),
        )
        conn.commit()  # keep the count; get_db rolls back on raise
        raise invalid

    conn.execute(
        """
        UPDATE users
        SET password_hash = %s, failed_login_attempts = 0, locked_until = NULL,
            email_verified = TRUE  -- the code came by email, so it is theirs
        WHERE id = %s
        """,
        (hash_password(data.new_password), reset["user_id"]),
    )
    conn.execute("UPDATE password_resets SET used_at = now() WHERE id = %s", (reset["id"],))
    log_access(conn, reset["user_id"], None, "password_reset", request)
    return {"message": "Your password has been changed. You can log in now."}


# ---------------- email verification on signup ----------------
# Not in the SRS; added by request. Works like "forgot password": a 6-digit
# code, only its hash stored, 10 minutes, 5 wrong tries, one per minute.

RESEND_REPLY = {
    "message": "If this email is waiting for verification, we have sent a "
               "new 6-digit code to it. It is valid for 10 minutes."
}


def send_verification_code(conn: DB, user: dict, background: BackgroundTasks) -> bool:
    """Makes a new code for an unverified user and emails it after the
    reply. False (nothing sent) if a code was sent less than a minute ago."""
    recent = conn.execute(
        """
        SELECT 1 FROM email_verifications
        WHERE user_id = %s
          AND created_at > now() - make_interval(secs => %s)
        """,
        (user["id"], VERIFY_RESEND_SECONDS),
    ).fetchone()
    if recent:
        return False

    code = f"{secrets.randbelow(1_000_000):06d}"
    # Only the newest code works.
    conn.execute(
        "UPDATE email_verifications SET used_at = now() WHERE user_id = %s AND used_at IS NULL",
        (user["id"],),
    )
    conn.execute(
        """
        INSERT INTO email_verifications (user_id, code_hash, expires_at)
        VALUES (%s, %s, now() + make_interval(mins => %s))
        """,
        (user["id"], hash_password(code), VERIFY_CODE_MINUTES),
    )
    background.add_task(
        send_email,
        user["email"],
        "Your Patient Tracker verification code",
        f"Hello {user['full_name']},\n\n"
        f"Welcome to Patient Tracker. Your code to verify your email is: {code}\n\n"
        f"It is valid for {VERIFY_CODE_MINUTES} minutes. If you did not create "
        f"an account, ignore this email.\n\n"
        f"Patient Tracker",
    )
    return True


@router.post("/verify-email")
def verify_email(conn: DBSession, data: VerifyEmailRequest):
    """Checks the signup code. After this the account can log in."""
    invalid = HTTPException(
        status.HTTP_400_BAD_REQUEST,
        "The code is wrong or has expired. Request a new code.",
    )
    row = conn.execute(
        """
        SELECT v.id, v.user_id, v.code_hash, v.attempts
        FROM email_verifications v
        JOIN users u ON u.id = v.user_id
        WHERE lower(u.email) = lower(%s) AND NOT u.email_verified
          AND v.used_at IS NULL AND v.expires_at > now()
        ORDER BY v.created_at DESC
        LIMIT 1
        """,
        (data.email,),
    ).fetchone()
    if row is None or row["attempts"] >= VERIFY_MAX_ATTEMPTS:
        raise invalid

    if not verify_password(data.code, row["code_hash"]):
        conn.execute(
            "UPDATE email_verifications SET attempts = attempts + 1 WHERE id = %s",
            (row["id"],),
        )
        conn.commit()  # keep the count; get_db rolls back on raise
        raise invalid

    conn.execute("UPDATE users SET email_verified = TRUE WHERE id = %s", (row["user_id"],))
    conn.execute("UPDATE email_verifications SET used_at = now() WHERE id = %s", (row["id"],))
    return {"message": "Your email is verified. You can log in now."}


@router.post("/resend-verification")
def resend_verification(
    conn: DBSession,
    data: ResendVerificationRequest,
    background: BackgroundTasks,
):
    """A new code (the old one stops working). Same reply whether or not
    the email is registered or already verified."""
    user = conn.execute(
        """
        SELECT id, full_name, email FROM users
        WHERE lower(email) = lower(%s) AND NOT email_verified AND is_active
        """,
        (data.email,),
    ).fetchone()
    if user is not None:
        send_verification_code(conn, user, background)
    return RESEND_REPLY


# ---------------- changing the login email or phone ----------------
# Added by request. Only the owner of the account (patient or caregiver)
# can do it, with their current password; a caregiver or doctor cannot
# change a patient's login. The new email must be confirmed with a code
# sent to it. The patient's profile always shows the login email, so the
# two cannot drift apart (routers/patients.py). Admins can set a new
# login email without a code (POST /admin/accounts/{id}/email).

USER_COLUMNS = """id, full_name, email, phone, role, preferred_language,
                  text_scale, created_at, email_verified"""

CHANGE_CODE_MINUTES = 10
CHANGE_MAX_ATTEMPTS = 5
CHANGE_RESEND_SECONDS = 60


def check_current_password(conn: DB, user: dict, password: str) -> None:
    row = conn.execute("SELECT password_hash FROM users WHERE id = %s", (user["id"],)).fetchone()
    if not verify_password(password, row["password_hash"]):
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "Your current password is wrong")


def email_taken(conn: DB, email: str, user_id: int) -> bool:
    return conn.execute(
        "SELECT 1 FROM users WHERE lower(email) = lower(%s) AND id <> %s", (email, user_id)
    ).fetchone() is not None


def own_patient_id(conn: DB, user_id: int) -> int | None:
    row = conn.execute("SELECT id FROM patients WHERE user_id = %s", (user_id,)).fetchone()
    return row["id"] if row else None


def apply_new_email(conn: DB, user_id: int, new_email: str) -> dict:
    """Sets the login email (verified) and the patient profile's email."""
    try:
        user = conn.execute(
            "UPDATE users SET email = %s, email_verified = TRUE WHERE id = %s RETURNING "
            + USER_COLUMNS,
            (new_email, user_id),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "An account with this email or phone already exists"
        )
    conn.execute(
        "UPDATE patients SET email = %s, updated_at = now() WHERE user_id = %s",
        (new_email, user_id),
    )
    return user


def tell_old_address(background: BackgroundTasks, old: str | None, new: str, name: str) -> None:
    """A short notice to the old address, so a change the owner did not
    make is noticed at once."""
    if old and old.lower() != new.lower():
        background.add_task(
            send_email, old,
            "Your Patient Tracker login email was changed",
            f"Hello {name},\n\n"
            f"The login email of your Patient Tracker account was changed "
            f"from {old} to {new}. From now on, log in with {new}.\n\n"
            f"If you did not do this, contact the hospital admin at once.\n\n"
            f"Patient Tracker",
        )


@router.post("/me/change-email")
def request_email_change(
    conn: DBSession,
    data: ChangeEmailRequest,
    background: BackgroundTasks,
    user: dict = Depends(require_roles("patient", "caregiver")),
):
    """Step 1: checks the password and emails a code to the new address."""
    check_current_password(conn, user, data.password)
    if user["email"] and user["email"].lower() == data.new_email.lower():
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "This is already your email")
    if email_taken(conn, data.new_email, user["id"]):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "An account with this email or phone already exists"
        )
    recent = conn.execute(
        """
        SELECT 1 FROM email_changes
        WHERE user_id = %s AND created_at > now() - make_interval(secs => %s)
        """,
        (user["id"], CHANGE_RESEND_SECONDS),
    ).fetchone()
    if recent:
        raise HTTPException(
            status.HTTP_429_TOO_MANY_REQUESTS,
            "Please wait a minute before asking for a new code",
        )

    code = f"{secrets.randbelow(1_000_000):06d}"
    conn.execute(
        "UPDATE email_changes SET used_at = now() WHERE user_id = %s AND used_at IS NULL",
        (user["id"],),
    )
    conn.execute(
        """
        INSERT INTO email_changes (user_id, new_email, code_hash, expires_at)
        VALUES (%s, %s, %s, now() + make_interval(mins => %s))
        """,
        (user["id"], data.new_email, hash_password(code), CHANGE_CODE_MINUTES),
    )
    background.add_task(
        send_email, data.new_email,
        "Confirm your new Patient Tracker email",
        f"Hello {user['full_name']},\n\n"
        f"Your code to confirm this as your new login email is: {code}\n\n"
        f"It is valid for {CHANGE_CODE_MINUTES} minutes. If you did not ask "
        f"for this, ignore this email.\n\nPatient Tracker",
    )
    return {"message": f"We have sent a 6-digit code to {data.new_email}. "
                       f"It is valid for {CHANGE_CODE_MINUTES} minutes."}


@router.post("/me/confirm-email", response_model=UserOut)
def confirm_email_change(
    conn: DBSession,
    data: ConfirmEmailChange,
    request: Request,
    background: BackgroundTasks,
    user: dict = Depends(require_roles("patient", "caregiver")),
):
    """Step 2: the code from the new address. Changes the login email (and
    the profile's), frees the old one, and tells the old address."""
    invalid = HTTPException(
        status.HTTP_400_BAD_REQUEST,
        "The code is wrong or has expired. Request a new code.",
    )
    change = conn.execute(
        """
        SELECT id, new_email, code_hash, attempts FROM email_changes
        WHERE user_id = %s AND used_at IS NULL AND expires_at > now()
        ORDER BY created_at DESC LIMIT 1
        """,
        (user["id"],),
    ).fetchone()
    if change is None or change["attempts"] >= CHANGE_MAX_ATTEMPTS:
        raise invalid
    if not verify_password(data.code, change["code_hash"]):
        conn.execute(
            "UPDATE email_changes SET attempts = attempts + 1 WHERE id = %s", (change["id"],)
        )
        conn.commit()  # keep the count; get_db rolls back on raise
        raise invalid

    conn.execute("UPDATE email_changes SET used_at = now() WHERE id = %s", (change["id"],))
    updated = apply_new_email(conn, user["id"], change["new_email"])
    log_access(conn, user["id"], own_patient_id(conn, user["id"]), "change_email", request,
               f"{user['email'] or '(none)'} → {change['new_email']}")
    tell_old_address(background, user["email"], change["new_email"], user["full_name"])
    return updated


@router.post("/me/change-phone", response_model=UserOut)
def change_phone(
    conn: DBSession,
    data: ChangePhoneRequest,
    request: Request,
    user: dict = Depends(require_roles("patient", "caregiver")),
):
    """The login phone, with the current password (no SMS code: there is
    no SMS service). The patient profile's phone changes with it."""
    check_current_password(conn, user, data.password)
    if data.new_phone == user["phone"]:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "This is already your phone number")
    try:
        updated = conn.execute(
            "UPDATE users SET phone = %s WHERE id = %s RETURNING " + USER_COLUMNS,
            (data.new_phone, user["id"]),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "An account with this email or phone already exists"
        )
    conn.execute(
        "UPDATE patients SET phone = %s, updated_at = now() WHERE user_id = %s",
        (data.new_phone, user["id"]),
    )
    log_access(conn, user["id"], own_patient_id(conn, user["id"]), "change_phone", request,
               f"{user['phone'] or '(none)'} → {data.new_phone}")
    return updated
