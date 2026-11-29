import secrets

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Request, status
from psycopg import errors

from access import log_access
from db import DBSession
from deps import get_current_user
from mailer import send_email
from schemas import (
    ForgotPasswordRequest,
    LoginRequest,
    PreferencesIn,
    RegisterRequest,
    ResetPasswordRequest,
    TokenResponse,
    UserOut,
)
from security import create_access_token, hash_password, verify_password

router = APIRouter(prefix="/auth", tags=["Auth"])

MAX_FAILED_ATTEMPTS = 5
LOCK_MINUTES = 15

# Forgot password
RESET_CODE_MINUTES = 15     # a code works for this long
RESET_MAX_ATTEMPTS = 5      # wrong codes before it stops working
RESET_RESEND_SECONDS = 60   # at most one new code per minute


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest, conn: DBSession):
    try:
        user = conn.execute(
            """
            INSERT INTO users (full_name, email, phone, password_hash, role)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id, full_name, email, phone, role,
                      preferred_language, text_scale, created_at
            """,
            (
                data.full_name.strip(),
                data.email,
                data.phone,
                hash_password(data.password),
                data.role,
            ),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email or phone already exists",
        )
    return user


@router.post("/login", response_model=TokenResponse)
def login(data: LoginRequest, conn: DBSession):
    identifier = data.identifier.strip()
    user = conn.execute(
        """
        SELECT id, full_name, email, phone, role, password_hash, is_active,
               locked_until > now() AS is_locked,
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
        SET password_hash = %s, failed_login_attempts = 0, locked_until = NULL
        WHERE id = %s
        """,
        (hash_password(data.new_password), reset["user_id"]),
    )
    conn.execute("UPDATE password_resets SET used_at = now() WHERE id = %s", (reset["id"],))
    log_access(conn, reset["user_id"], None, "password_reset", request)
    return {"message": "Your password has been changed. You can log in now."}
