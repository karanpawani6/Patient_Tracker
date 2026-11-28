"""Administration, E5 (FR-23): doctor and receptionist accounts.

    GET  /admin/staff?role=&q=             doctors and receptionists
    POST /admin/staff                      create one (FR-23, US-19)
    PUT  /admin/staff/{id}                 edit name, contact, doctor details
    POST /admin/staff/{id}/deactivate      turn login off (nothing is deleted)
    POST /admin/staff/{id}/activate        turn it on again
    POST /admin/staff/{id}/password        set a new password (also unlocks)

Only admins use these. They only touch accounts whose role is doctor or
receptionist, so they can never change an admin, patient or caregiver.

A deactivated user cannot log in (403), and get_current_user rejects their
token on the very next request, so they are logged out at once.
Deactivating a doctor does not move their patients: the admin reassigns
them (FR-24), and booking with an inactive doctor is refused meanwhile.

Every change is written to access_logs with patient_id NULL, so the admin
log viewer (FR-26) shows who changed which account.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from psycopg import errors

from access import describe_changes, log_access
from db import DB, DBSession
from deps import require_roles
from schemas import NewPassword, StaffCreate, StaffOut, StaffUpdate
from security import hash_password

router = APIRouter(prefix="/admin", tags=["Administration"])

STAFF_SELECT = """
    SELECT u.id, u.full_name, u.email, u.phone, u.role, u.is_active, u.created_at,
           d.specialization, d.license_number,
           (SELECT count(*) FROM patients p
            WHERE p.assigned_doctor_id = u.id AND NOT p.is_archived)::int AS patient_count
    FROM users u
    LEFT JOIN doctors d ON d.user_id = u.id
    WHERE u.role IN ('doctor', 'receptionist')
"""


def load_staff(conn: DB, user_id: int) -> dict:
    staff = conn.execute(STAFF_SELECT + " AND u.id = %s", (user_id,)).fetchone()
    if staff is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Staff account not found")
    return staff


def duplicate_message(e: errors.UniqueViolation) -> str:
    """Which unique rule was broken, in words the admin understands."""
    name = e.diag.constraint_name or ""
    if "license" in name:
        return "Another doctor already has this licence number"
    return "An account with this email or phone already exists"


# ---------------- endpoints ----------------

@router.get("/staff", response_model=list[StaffOut])
def list_staff(
    conn: DBSession,
    role: str | None = Query(None, pattern="^(doctor|receptionist)$"),
    q: str = Query("", max_length=100),
    admin: dict = Depends(require_roles("admin")),
):
    q = q.strip()
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return conn.execute(
        STAFF_SELECT
        + """
          AND (%(role)s::text IS NULL OR u.role = %(role)s)
          AND (%(q)s = '' OR u.full_name ILIKE %(like)s OR u.email ILIKE %(like)s
               OR u.phone ILIKE %(like)s)
        ORDER BY u.is_active DESC, u.role, u.full_name
        """,
        {"role": role, "q": q, "like": f"%{escaped}%"},
    ).fetchall()


@router.post("/staff", response_model=StaffOut, status_code=status.HTTP_201_CREATED)
def create_staff(
    conn: DBSession,
    data: StaffCreate,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """FR-23. The user row and (for a doctor) the doctors row are saved in
    the same transaction: both or neither."""
    try:
        new_id = conn.execute(
            """
            INSERT INTO users (full_name, email, phone, password_hash, role)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
            """,
            (data.full_name, data.email, data.phone, hash_password(data.password), data.role),
        ).fetchone()["id"]
        if data.role == "doctor":
            conn.execute(
                """
                INSERT INTO doctors (user_id, specialization, license_number)
                VALUES (%s, %s, %s)
                """,
                (new_id, data.specialization, data.license_number),
            )
    except errors.UniqueViolation as e:
        raise HTTPException(status.HTTP_409_CONFLICT, duplicate_message(e))

    log_access(conn, admin["id"], None, "create_staff", request,
               f"{data.role} {data.full_name}")
    return load_staff(conn, new_id)


@router.put("/staff/{user_id}", response_model=StaffOut)
def update_staff(
    conn: DBSession,
    user_id: int,
    data: StaffUpdate,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    old = load_staff(conn, user_id)  # 404 unless a doctor or receptionist
    if old["role"] == "doctor" and not (data.specialization and data.license_number):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT,
            "A doctor needs a specialization and a licence number",
        )
    try:
        conn.execute(
            "UPDATE users SET full_name = %s, email = %s, phone = %s WHERE id = %s",
            (data.full_name, data.email, data.phone, user_id),
        )
        if old["role"] == "doctor":
            # Also completes a doctor account that has no doctors row yet.
            conn.execute(
                """
                INSERT INTO doctors (user_id, specialization, license_number)
                VALUES (%s, %s, %s)
                ON CONFLICT (user_id) DO UPDATE
                SET specialization = EXCLUDED.specialization,
                    license_number = EXCLUDED.license_number
                """,
                (user_id, data.specialization, data.license_number),
            )
    except errors.UniqueViolation as e:
        raise HTTPException(status.HTTP_409_CONFLICT, duplicate_message(e))

    new = data.model_dump()
    if old["role"] != "doctor":
        new.pop("specialization")
        new.pop("license_number")
    log_access(conn, admin["id"], None, "edit_staff", request,
               f"{old['full_name']}: {describe_changes(old, new) or 'no changes'}")
    return load_staff(conn, user_id)


def set_active(conn: DB, admin: dict, user_id: int, active: bool, request: Request) -> dict:
    staff = load_staff(conn, user_id)
    conn.execute("UPDATE users SET is_active = %s WHERE id = %s", (active, user_id))
    log_access(conn, admin["id"], None,
               "activate_staff" if active else "deactivate_staff", request,
               f"{staff['role']} {staff['full_name']}")
    return load_staff(conn, user_id)


@router.post("/staff/{user_id}/deactivate", response_model=StaffOut)
def deactivate_staff(
    conn: DBSession,
    user_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """FR-23: login is turned off; the account and everything it did stay."""
    return set_active(conn, admin, user_id, False, request)


@router.post("/staff/{user_id}/activate", response_model=StaffOut)
def activate_staff(
    conn: DBSession,
    user_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    return set_active(conn, admin, user_id, True, request)


@router.post("/staff/{user_id}/password", status_code=status.HTTP_204_NO_CONTENT)
def set_staff_password(
    conn: DBSession,
    user_id: int,
    data: NewPassword,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """The admin sets a new password (e.g. a receptionist forgot theirs and
    has no email). It also lifts a lock from wrong passwords (FR-03). The
    admin tells the person the new password in person."""
    staff = load_staff(conn, user_id)
    conn.execute(
        """
        UPDATE users
        SET password_hash = %s, failed_login_attempts = 0, locked_until = NULL
        WHERE id = %s
        """,
        (hash_password(data.new_password), user_id),
    )
    log_access(conn, admin["id"], None, "set_staff_password", request,
               f"{staff['role']} {staff['full_name']}")
