from fastapi import APIRouter, Depends, HTTPException, status
from psycopg import errors

from db import DB, get_db
from deps import get_current_user
from schemas import LoginRequest, RegisterRequest, TokenResponse, UserOut
from security import create_access_token, hash_password, verify_password

router = APIRouter(prefix="/auth", tags=["Auth"])

MAX_FAILED_ATTEMPTS = 5
LOCK_MINUTES = 15


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest, conn: DB = Depends(get_db)):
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
def login(data: LoginRequest, conn: DB = Depends(get_db)):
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