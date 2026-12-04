"""Test setup: a separate, throwaway database.

The tests never touch the real database. Before the app is imported,
DATABASE_URL is pointed at `patient_tracker_test` (same server and login as
in .env). That database is dropped and rebuilt from sql/001...sql files at
the start of every test run, so each run starts empty.

Run from backend/:
    python -m pytest
"""

import os
import sys
from pathlib import Path
from uuid import uuid4

import psycopg
import pytest
from dotenv import dotenv_values

BACKEND = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BACKEND))

TEST_DB = "patient_tracker_test"
REAL_URL = dotenv_values(BACKEND / ".env")["DATABASE_URL"]
SERVER_URL, _, _ = REAL_URL.rpartition("/")
TEST_URL = f"{SERVER_URL}/{TEST_DB}"

# Must happen before main/db is imported: db.py reads DATABASE_URL once.
os.environ["DATABASE_URL"] = TEST_URL
os.environ["REMINDER_CHECK_SECONDS"] = "3600"  # the background check runs once
# Emails are printed, never sent. Set to empty rather than removed: the app's
# load_dotenv() would put a removed SMTP_HOST back from .env, but it never
# overwrites a variable that exists, and mailer.py treats empty as not set.
os.environ["SMTP_HOST"] = ""
os.environ["BREVO_API_KEY"] = ""  # same for the Brevo web API


def _rebuild_test_database() -> None:
    with psycopg.connect(f"{SERVER_URL}/postgres", autocommit=True) as conn:
        conn.execute(f'DROP DATABASE IF EXISTS "{TEST_DB}" WITH (FORCE)')
        conn.execute(f'CREATE DATABASE "{TEST_DB}"')
    with psycopg.connect(TEST_URL, autocommit=True) as conn:
        for sql_file in sorted((BACKEND / "sql").glob("*.sql")):
            conn.execute(sql_file.read_text(encoding="utf-8"))


_rebuild_test_database()

from fastapi.testclient import TestClient  # noqa: E402

from main import app  # noqa: E402
from security import hash_password  # noqa: E402

PASSWORD = "password123"


@pytest.fixture(scope="session")
def client():
    with TestClient(app) as c:
        yield c


@pytest.fixture(scope="session")
def db():
    """A direct connection for checking what was really saved."""
    with psycopg.connect(TEST_URL, autocommit=True,
                         row_factory=psycopg.rows.dict_row) as conn:
        yield conn


def unique_email(prefix: str = "user") -> str:
    return f"{prefix}.{uuid4().hex[:10]}@test.com"


def unique_phone() -> str:
    return "0300" + str(uuid4().int)[:7]


class Account:
    def __init__(self, client, user: dict, token: str):
        self.client = client
        self.user = user
        self.id = user["id"]
        self.token = token
        self.headers = {"Authorization": f"Bearer {token}"}

    def get(self, url, **kw):
        return self.client.get(url, headers=self.headers, **kw)

    def post(self, url, **kw):
        return self.client.post(url, headers=self.headers, **kw)

    def put(self, url, **kw):
        return self.client.put(url, headers=self.headers, **kw)

    def patch(self, url, **kw):
        return self.client.patch(url, headers=self.headers, **kw)

    def delete(self, url, **kw):
        return self.client.delete(url, headers=self.headers, **kw)


def login(client, identifier: str, password: str = PASSWORD) -> Account:
    r = client.post("/auth/login", json={"identifier": identifier, "password": password})
    assert r.status_code == 200, r.text
    return Account(client, r.json()["user"], r.json()["access_token"])


@pytest.fixture
def make_user(client, db):
    """make_user("patient") registers and logs in; staff and admins are
    created in the database or through the admin API."""

    def _make(role: str = "patient", name: str = "Test User", email: str | None = None):
        email = email or unique_email(role)
        if role in ("patient", "caregiver"):
            r = client.post("/auth/register", json={
                "full_name": name, "email": email, "password": PASSWORD, "role": role,
            })
            assert r.status_code == 201, r.text
            # Skip the emailed code (tested in test_auth.py) so tests can log in.
            db.execute("UPDATE users SET email_verified = TRUE WHERE id = %s",
                       (r.json()["id"],))
        else:
            row = db.execute(
                "INSERT INTO users (full_name, email, password_hash, role) "
                "VALUES (%s, %s, %s, %s) RETURNING id",
                (name, email, hash_password(PASSWORD), role),
            ).fetchone()
            if role == "doctor":
                db.execute(
                    "INSERT INTO doctors (user_id, specialization, license_number) "
                    "VALUES (%s, 'General', %s)", (row["id"], uuid4().hex[:12]),
                )
                # Every day, all day, so tests can book any day/time.
                db.execute(
                    "INSERT INTO doctor_schedules (doctor_id, weekday, start_time, end_time) "
                    "SELECT %s, d, '00:00', '23:59' FROM generate_series(0, 6) d",
                    (row["id"],),
                )
        return login(client, email)

    return _make


PROFILE = {
    "full_name": "Ali Khan", "date_of_birth": "1990-05-01",
    "gender": "male", "blood_group": "O+",
}


@pytest.fixture
def patient_with_profile(make_user):
    def _make(**profile):
        acc = make_user("patient", name=profile.get("full_name", "Ali Khan"))
        r = acc.post("/patients/me", json={**PROFILE, **profile})
        assert r.status_code == 201, r.text
        acc.patient = r.json()
        acc.pid = acc.patient["id"]
        return acc

    return _make
