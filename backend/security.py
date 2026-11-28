import os
from datetime import datetime, timedelta, timezone

import jwt
from dotenv import load_dotenv
from pwdlib import PasswordHash

load_dotenv()

JWT_SECRET = os.environ["JWT_SECRET"]
JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_MINUTES = int(os.getenv("ACCESS_TOKEN_MINUTES", "60"))

password_hasher = PasswordHash.recommended()


def hash_password(password: str) -> str:
    return password_hasher.hash(password)


def verify_password(password: str, hashed: str) -> bool:
    return password_hasher.verify(password, hashed)


def create_access_token(user_id: int, role: str) -> str:
    expires = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_MINUTES)
    payload = {"sub": str(user_id), "role": role, "exp": expires}
    return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)


def decode_access_token(token: str) -> dict:
    return jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])

# ---------------- short-lived report links (FR-07) ----------------
# A browser tab cannot send our Authorization header, so to open a report
# the app first asks for a link carrying its own token. That token:
#   - has no "sub", so get_current_user rejects it as a login token;
#   - has purpose "report", so a login token is not accepted as a link;
#   - names one report and expires after REPORT_LINK_MINUTES.
REPORT_LINK_MINUTES = 2


def create_report_token(report_id: int, user_id: int) -> str:
    expires = datetime.now(timezone.utc) + timedelta(minutes=REPORT_LINK_MINUTES)
    payload = {"purpose": "report", "rid": report_id, "uid": user_id, "exp": expires}
    return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)


def decode_report_token(token: str) -> dict:
    """Raises jwt.PyJWTError (or KeyError) if the token is invalid."""
    payload = jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])
    if payload["purpose"] != "report":
        raise jwt.InvalidTokenError("Not a report link")
    return payload
