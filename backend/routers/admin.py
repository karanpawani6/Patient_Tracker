"""Administration, E5 (FR-23): doctor and receptionist accounts.

    GET  /admin/staff?role=&q=             doctors and receptionists
    POST /admin/staff                      create one (FR-23, US-19)
    PUT  /admin/staff/{id}                 edit name, contact, doctor details
    POST /admin/staff/{id}/deactivate      turn login off (nothing is deleted)
    POST /admin/staff/{id}/activate        turn it on again
    POST /admin/staff/{id}/password        set a new password (also unlocks)

Assigning patients, E5 (FR-24):

    GET  /admin/patients?q=&doctor_id=&unassigned=   patients and their doctor
    PUT  /admin/patients/{id}/doctor                 assign or reassign (US-20)

Access logs, E6 (FR-26):

    GET  /admin/logs?user_id=&patient_id=&user_q=&patient_q=&only_denied=&before_id=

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
from routers.activity import describe_log, kind
from routers.reception import SUMMARY_COLUMNS
from schemas import (
    AdminPatientOut,
    AssignDoctorIn,
    AssignDoctorOut,
    LogEntryOut,
    NewPassword,
    StaffCreate,
    StaffOut,
    StaffUpdate,
)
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


# ---------------- assigning patients to doctors (FR-24) ----------------

ADMIN_PATIENT_SELECT = "SELECT " + SUMMARY_COLUMNS + """,
           p.assigned_doctor_id, du.full_name AS assigned_doctor_name,
           (SELECT count(*) FROM appointments a
            WHERE a.patient_id = p.id AND a.doctor_id = p.assigned_doctor_id
              AND a.status = 'booked' AND a.start_time > now())::int
               AS upcoming_appointments
    FROM patients p
    JOIN users reg ON reg.id = p.registered_by
    LEFT JOIN users du ON du.id = p.assigned_doctor_id
    WHERE NOT p.is_archived
"""


@router.get("/patients", response_model=list[AdminPatientOut])
def list_patients(
    conn: DBSession,
    q: str = Query("", max_length=100),
    doctor_id: int | None = Query(None, description="Only this doctor's patients"),
    unassigned: bool = Query(False, description="Only patients without a doctor"),
    admin: dict = Depends(require_roles("admin")),
):
    """Search by Patient ID, name or phone, like the doctor and the
    receptionist do. Patients without a doctor come first: they cannot
    book appointments until one is assigned."""
    q = q.strip()
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    digits = "".join(ch for ch in q if ch.isdigit())
    return conn.execute(
        ADMIN_PATIENT_SELECT
        + """
          AND (%(q)s = ''
               OR p.patient_code ILIKE %(like)s
               OR p.full_name ILIKE %(like)s
               OR (%(digits)s <> '' AND
                   regexp_replace(p.phone, '[^0-9]', '', 'g') LIKE %(digits_like)s))
          AND (%(doctor)s::bigint IS NULL OR p.assigned_doctor_id = %(doctor)s)
          AND (NOT %(unassigned)s OR p.assigned_doctor_id IS NULL)
        ORDER BY p.assigned_doctor_id IS NOT NULL, p.full_name
        LIMIT 200
        """,
        {"q": q, "like": f"%{escaped}%", "digits": digits, "digits_like": f"%{digits}%",
         "doctor": doctor_id, "unassigned": unassigned},
    ).fetchall()


@router.put("/patients/{patient_id}/doctor", response_model=AssignDoctorOut)
def assign_doctor(
    conn: DBSession,
    patient_id: int,
    data: AssignDoctorIn,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """FR-24, US-20. The previous doctor loses access at once, because
    access is checked against assigned_doctor_id on every request (NFR-03,
    access.can_access_patient). The patient's upcoming booked appointments
    with the previous doctor are cancelled (kept, not deleted), so that
    doctor's list does not show a patient they can no longer open; the
    patient books again with the new doctor. All in one transaction."""
    patient = conn.execute(
        """
        SELECT p.id, p.full_name, p.assigned_doctor_id, du.full_name AS old_doctor
        FROM patients p LEFT JOIN users du ON du.id = p.assigned_doctor_id
        WHERE p.id = %s AND NOT p.is_archived
        FOR UPDATE OF p
        """,
        (patient_id,),
    ).fetchone()
    if patient is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient not found")

    doctor = conn.execute(
        """
        SELECT u.id, u.full_name, u.is_active
        FROM users u JOIN doctors d ON d.user_id = u.id
        WHERE u.id = %s AND u.role = 'doctor'
        """,
        (data.doctor_id,),
    ).fetchone()
    if doctor is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Doctor not found")
    if not doctor["is_active"]:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "This doctor's account is deactivated"
        )

    old_id = patient["assigned_doctor_id"]
    if old_id == doctor["id"]:  # nothing to change
        return {"patient": load_admin_patient(conn, patient_id), "cancelled_appointments": 0}

    cancelled = 0
    if old_id is not None:
        cancelled = conn.execute(
            """
            UPDATE appointments SET status = 'cancelled'
            WHERE patient_id = %s AND doctor_id = %s
              AND status = 'booked' AND start_time > now()
            """,
            (patient_id, old_id),
        ).rowcount
    conn.execute(
        "UPDATE patients SET assigned_doctor_id = %s WHERE id = %s",
        (doctor["id"], patient_id),
    )

    details = (f"Dr. {patient['old_doctor']} → Dr. {doctor['full_name']}"
               if old_id else f"Dr. {doctor['full_name']}")
    if cancelled:
        details += (f"; {cancelled} upcoming appointment"
                    f"{'s' if cancelled != 1 else ''} with the previous doctor cancelled")
    log_access(conn, admin["id"], patient_id, "assign_doctor", request, details)
    return {"patient": load_admin_patient(conn, patient_id), "cancelled_appointments": cancelled}


def load_admin_patient(conn: DB, patient_id: int) -> dict:
    return conn.execute(ADMIN_PATIENT_SELECT + " AND p.id = %s", (patient_id,)).fetchone()


# ---------------- access log viewer (FR-26) ----------------

def like_pattern(text: str) -> str:
    """'%text%' for ILIKE, with % and _ in the text matched literally."""
    escaped = text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


@router.get("/logs", response_model=list[LogEntryOut])
def view_logs(
    conn: DBSession,
    user_id: int | None = Query(None, description="Only this user"),
    patient_id: int | None = Query(None, description="Only this patient"),
    user_q: str = Query("", max_length=100, description="User name or email contains"),
    patient_q: str = Query("", max_length=100, description="Patient ID or name contains"),
    only_denied: bool = Query(False, description="Only refused attempts"),
    before_id: int | None = Query(None, description="Older than this row (Load more)"),
    limit: int = Query(100, ge=1, le=500),
    admin: dict = Depends(require_roles("admin")),
):
    """FR-26, US-21: who opened or changed which record, and when, newest
    first. Includes views and refused attempts, which the patient's own
    activity page leaves out. Paging: the app sends the id of the last row
    it has as before_id to get the next, older rows.

    Looking at the log is not itself logged: it is read-only and only
    admins can do it."""
    user_q, patient_q = user_q.strip(), patient_q.strip()
    rows = conn.execute(
        """
        SELECT l.id, l.created_at, l.user_id, u.full_name AS user_name,
               u.role AS user_role, l.patient_id, p.patient_code,
               p.full_name AS patient_name, l.action, l.details, l.ip_address
        FROM access_logs l
        JOIN users u ON u.id = l.user_id
        LEFT JOIN patients p ON p.id = l.patient_id
        WHERE (%(user_id)s::bigint IS NULL OR l.user_id = %(user_id)s)
          AND (%(patient_id)s::bigint IS NULL OR l.patient_id = %(patient_id)s)
          AND (%(user_q)s = '' OR u.full_name ILIKE %(user_like)s
               OR u.email ILIKE %(user_like)s)
          AND (%(patient_q)s = '' OR p.patient_code ILIKE %(patient_like)s
               OR p.full_name ILIKE %(patient_like)s)
          AND (NOT %(only_denied)s OR l.action LIKE %(denied)s)
          AND (%(before_id)s::bigint IS NULL OR l.id < %(before_id)s)
        ORDER BY l.id DESC
        LIMIT %(limit)s
        """,
        {"user_id": user_id, "patient_id": patient_id,
         "user_q": user_q, "user_like": like_pattern(user_q),
         "patient_q": patient_q, "patient_like": like_pattern(patient_q),
         "only_denied": only_denied, "denied": "denied:%",
         "before_id": before_id, "limit": limit},
    ).fetchall()
    return [
        {**row, "description": describe_log(row["action"]), "kind": kind(row["action"])}
        for row in rows
    ]
