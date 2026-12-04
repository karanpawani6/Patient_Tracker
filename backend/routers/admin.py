"""Administration, E5 and E6.

Staff accounts (FR-23):

    GET  /admin/staff?role=&q=             doctors and receptionists
    POST /admin/staff                      create one (FR-23, US-19)
    PUT  /admin/staff/{id}                 edit name, contact, doctor details
    POST /admin/staff/{id}/deactivate      turn login off (nothing is deleted)
    POST /admin/staff/{id}/activate        turn it on again
    POST /admin/staff/{id}/password        set a new password (also unlocks)

Doctors' working hours and leave (Step 8D):

    GET  /admin/staff/{id}/hours           a doctor's weekly working hours
    PUT  /admin/staff/{id}/hours           replace them
    GET  /admin/staff/{id}/leaves          leave not ended yet
    POST /admin/staff/{id}/leaves          add leave (sick, holiday)
    POST /admin/leaves/{id}/remove         take it back (archived, FR-27)

Affected appointments (FR-24 as the developer means it, Step 8D): patients
choose their doctor themselves; the admin only steps in when a booked
doctor becomes unavailable.

    GET  /admin/appointments/today                  every appointment today, in
                                                    time order ("Today" tab)
    GET  /admin/appointments/affected               upcoming bookings the doctor
                                                    can no longer keep
                                                    ("Needs attention" tab)
    GET  /admin/appointments/{id}/alternatives      doctors free at that time
    POST /admin/appointments/{id}/move              give it to another doctor
    (cancelling uses POST /appointments/{id}/cancel, which admins may call;
    it frees the slot and emails the patient)

Patient and caregiver accounts (Step 8E):

    GET  /admin/patients?q=&archived=      find patients, archived ones apart
    POST /admin/patients/{id}/archive      archive a whole record (FR-27)
    POST /admin/patients/{id}/restore      bring it back
    GET  /admin/caregivers?q=              caregiver accounts
    PUT  /admin/caregivers/{id}            correct name and phone
    POST /admin/caregivers/{id}/deactivate turn login off (and /activate)
    GET  /admin/caregivers/{id}/links      their approved and pending links
    POST /admin/caregiver-links/{id}/remove   take a caregiver's access away
                                           (added by request; FR-04 lets
                                           the patient do it, this lets an
                                           admin help when they cannot)
    POST /admin/accounts/{id}/password     new password for a patient or
                                           caregiver (phone-only accounts)
    POST /admin/accounts/{id}/email        new login email, no code (the
                                           person lost the old address)

Access logs, E6 (FR-26):

    GET  /admin/logs?user_id=&patient_id=&user_q=&patient_q=&only_denied=&before_id=

Only admins use these. Staff endpoints only touch accounts whose role is
doctor or receptionist, so they can never change an admin, patient or
caregiver.

A deactivated user cannot log in (403), and get_current_user rejects their
token on the very next request, so they are logged out at once. A
deactivated doctor's upcoming appointments appear in the affected list.

Every change is written to access_logs, so the admin log viewer (FR-26)
shows who changed what.
"""

from datetime import datetime, time, timedelta

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query, Request, status
from psycopg import errors

from access import describe_changes, log_access
from db import DB, DBSession
from deps import require_roles
from routers.activity import describe_log, kind
from routers.appointments import APPOINTMENT_SELECT
from routers.auth import apply_new_email, tell_old_address
from routers.caregivers import LINK_SELECT
from routers.reception import SUMMARY_COLUMNS
from schedule import (
    CLINIC_TZ,
    WEEKDAYS,
    clinic_today,
    clock,
    has_booking_that_day,
    is_bookable_slot,
    lock_patient,
    show_time,
)
from schemas import (
    AdminPatientOut,
    AdminSetEmail,
    AffectedAppointmentOut,
    AppointmentOut,
    ArchivePatientOut,
    CaregiverAccountOut,
    CaregiverLinkOut,
    CaregiverUpdate,
    DoctorChoice,
    LeaveIn,
    LeaveOut,
    LogEntryOut,
    MoveAppointmentIn,
    NewPassword,
    StaffCreate,
    StaffOut,
    StaffUpdate,
    WorkingHours,
)
from security import hash_password

router = APIRouter(prefix="/admin", tags=["Administration"])

STAFF_SELECT = """
    SELECT u.id, u.full_name, u.email, u.phone, u.role, u.is_active, u.created_at,
           d.specialization, d.license_number,
           (SELECT count(*) FROM appointments a
            WHERE a.doctor_id = u.id AND a.status = 'booked'
              AND a.start_time > now())::int AS upcoming_appointments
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
            # Usual hours to start with (Monday to Saturday, 09:00 to 17:00);
            # the admin changes them in "Working hours".
            conn.execute(
                """
                INSERT INTO doctor_schedules (doctor_id, weekday, start_time, end_time)
                SELECT %s, day, '09:00', '17:00' FROM generate_series(0, 5) AS day
                """,
                (new_id,),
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


# ---------------- doctors' working hours and leave (Step 8D) ----------------

def load_doctor_account(conn: DB, user_id: int) -> dict:
    staff = load_staff(conn, user_id)
    if staff["role"] != "doctor":
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Doctor not found")
    if staff["specialization"] is None:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "Complete this doctor's specialization and licence first (Edit).",
        )
    return staff


def hours_text(hours: list[dict]) -> str:
    """'Mon 9:00 AM-5:00 PM, Wed 10:00 AM-2:00 PM' for the access log."""
    return ", ".join(
        f"{WEEKDAYS[h['weekday']][:3]} {clock(h['start_time'])}-{clock(h['end_time'])}"
        for h in sorted(hours, key=lambda h: h["weekday"])
    ) or "no working days"


@router.get("/staff/{user_id}/hours", response_model=list[WorkingHours])
def get_hours(
    conn: DBSession,
    user_id: int,
    admin: dict = Depends(require_roles("admin")),
):
    load_doctor_account(conn, user_id)
    return conn.execute(
        """
        SELECT weekday, start_time, end_time FROM doctor_schedules
        WHERE doctor_id = %s ORDER BY weekday
        """,
        (user_id,),
    ).fetchall()


@router.put("/staff/{user_id}/hours", response_model=list[WorkingHours])
def set_hours(
    conn: DBSession,
    user_id: int,
    hours: list[WorkingHours],
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """Replaces the doctor's whole week: a day not sent is a day off.
    Appointments already booked are not changed; any that now fall outside
    the hours appear in the affected list, for the admin to cancel or move."""
    doctor = load_doctor_account(conn, user_id)
    if len({h.weekday for h in hours}) != len(hours):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "Each day can appear only once"
        )
    old = conn.execute(
        "SELECT weekday, start_time, end_time FROM doctor_schedules WHERE doctor_id = %s",
        (user_id,),
    ).fetchall()
    conn.execute("DELETE FROM doctor_schedules WHERE doctor_id = %s", (user_id,))
    with conn.cursor() as cur:
        cur.executemany(
            """
            INSERT INTO doctor_schedules (doctor_id, weekday, start_time, end_time)
            VALUES (%s, %s, %s, %s)
            """,
            [(user_id, h.weekday, h.start_time, h.end_time) for h in hours],
        )
    new = [h.model_dump() for h in hours]
    log_access(conn, admin["id"], None, "set_doctor_hours", request,
               f"Dr. {doctor['full_name']}: {hours_text(old)} → {hours_text(new)}")
    return sorted(new, key=lambda h: h["weekday"])


@router.get("/staff/{user_id}/leaves", response_model=list[LeaveOut])
def list_leaves(
    conn: DBSession,
    user_id: int,
    admin: dict = Depends(require_roles("admin")),
):
    """Leave that has not ended yet, soonest first."""
    load_doctor_account(conn, user_id)
    return conn.execute(
        """
        SELECT id, start_date, end_date, reason FROM doctor_leaves
        WHERE doctor_id = %s AND NOT is_archived AND end_date >= %s
        ORDER BY start_date
        """,
        (user_id, clinic_today()),
    ).fetchall()


@router.post(
    "/staff/{user_id}/leaves", response_model=LeaveOut, status_code=status.HTTP_201_CREATED
)
def add_leave(
    conn: DBSession,
    user_id: int,
    data: LeaveIn,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """No new bookings on these days. Appointments already booked on them
    appear in the affected list."""
    doctor = load_doctor_account(conn, user_id)
    if data.end_date < clinic_today():
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "This leave is already over"
        )
    leave = conn.execute(
        """
        INSERT INTO doctor_leaves (doctor_id, start_date, end_date, reason, created_by)
        VALUES (%s, %s, %s, %s, %s)
        RETURNING id, start_date, end_date, reason
        """,
        (user_id, data.start_date, data.end_date, data.reason or None, admin["id"]),
    ).fetchone()
    log_access(conn, admin["id"], None, "add_doctor_leave", request,
               f"Dr. {doctor['full_name']}: {data.start_date} to {data.end_date}"
               + (f" ({data.reason})" if data.reason else ""))
    return leave


@router.post("/leaves/{leave_id}/remove", status_code=status.HTTP_204_NO_CONTENT)
def remove_leave(
    conn: DBSession,
    leave_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """The doctor is available on those days again. The row is archived,
    not deleted (FR-27)."""
    leave = conn.execute(
        """
        UPDATE doctor_leaves l SET is_archived = TRUE
        FROM users u
        WHERE l.id = %s AND NOT l.is_archived AND u.id = l.doctor_id
        RETURNING l.start_date, l.end_date, u.full_name
        """,
        (leave_id,),
    ).fetchone()
    if leave is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Leave not found")
    log_access(conn, admin["id"], None, "remove_doctor_leave", request,
               f"Dr. {leave['full_name']}: {leave['start_date']} to {leave['end_date']}")


# ---------------- affected appointments (Step 8D) ----------------

# Why a booked, upcoming appointment can no longer go ahead as booked, or
# NULL if it can. Dates and times are compared in the clinic's time zone.
# isodow: Monday = 1 ... Sunday = 7, so minus 1 gives our weekday numbers.
AFFECTED_REASON = """
    CASE
        WHEN NOT du.is_active THEN 'The doctor''s account is deactivated'
        WHEN EXISTS (
            SELECT 1 FROM doctor_leaves l
            WHERE l.doctor_id = a.doctor_id AND NOT l.is_archived
              AND (a.start_time AT TIME ZONE 'Asia/Karachi')::date
                  BETWEEN l.start_date AND l.end_date
        ) THEN 'The doctor is on leave that day'
        WHEN NOT EXISTS (
            SELECT 1 FROM doctor_schedules s
            WHERE s.doctor_id = a.doctor_id
              AND s.weekday = extract(isodow FROM a.start_time AT TIME ZONE 'Asia/Karachi') - 1
              AND (a.start_time AT TIME ZONE 'Asia/Karachi')::time >= s.start_time
              AND (a.end_time AT TIME ZONE 'Asia/Karachi')::time <= s.end_time
        ) THEN 'Outside the doctor''s working hours'
    END
"""


@router.get("/appointments/today", response_model=list[AppointmentOut])
def todays_appointments(
    conn: DBSession,
    admin: dict = Depends(require_roles("admin")),
):
    """Every appointment of today (clinic time), any status, in time order,
    so the admin sees the whole day. Booked ones still to come can be
    cancelled. Not logged: it is a list like the doctor's day."""
    start = datetime.combine(clinic_today(), time(0, 0), CLINIC_TZ)
    return conn.execute(
        APPOINTMENT_SELECT
        + """
        WHERE a.start_time >= %s AND a.start_time < %s
        ORDER BY a.start_time, du.full_name
        """,
        (start, start + timedelta(days=1)),
    ).fetchall()


@router.get("/appointments/affected", response_model=list[AffectedAppointmentOut])
def affected_appointments(
    conn: DBSession,
    admin: dict = Depends(require_roles("admin")),
):
    """Upcoming booked appointments whose doctor is deactivated, on leave
    that day, or no longer works at that time. Soonest first."""
    query = APPOINTMENT_SELECT.replace(
        "SELECT a.id,", "SELECT " + AFFECTED_REASON + " AS problem, a.id,", 1
    )
    return conn.execute(
        "SELECT * FROM (" + query + """
            WHERE a.status = 'booked' AND a.start_time > now()
        ) booked
        WHERE problem IS NOT NULL
        ORDER BY start_time
        """
    ).fetchall()


def load_upcoming_booking(conn: DB, appointment_id: int) -> dict:
    appt = conn.execute(
        APPOINTMENT_SELECT
        + " WHERE a.id = %s AND a.status = 'booked' AND a.start_time > now()",
        (appointment_id,),
    ).fetchone()
    if appt is None:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND, "No upcoming booked appointment with this id"
        )
    return appt


@router.get(
    "/appointments/{appointment_id}/alternatives", response_model=list[DoctorChoice]
)
def alternative_doctors(
    conn: DBSession,
    appointment_id: int,
    admin: dict = Depends(require_roles("admin")),
):
    """Other active doctors who work at exactly that time, are not on leave
    and have that slot free. Same specialization first."""
    appt = load_upcoming_booking(conn, appointment_id)
    candidates = conn.execute(
        """
        SELECT u.id, u.full_name, d.specialization,
               d.specialization = (SELECT specialization FROM doctors
                                   WHERE user_id = %(old)s) AS same_specialization
        FROM users u JOIN doctors d ON d.user_id = u.id
        WHERE u.role = 'doctor' AND u.is_active AND u.id <> %(old)s
          AND NOT EXISTS (SELECT 1 FROM appointments a
                          WHERE a.doctor_id = u.id AND a.start_time = %(start)s
                            AND a.status <> 'cancelled')
        ORDER BY same_specialization DESC, u.full_name
        """,
        {"old": appt["doctor_id"], "start": appt["start_time"]},
    ).fetchall()
    return [
        c for c in candidates
        if is_bookable_slot(conn, c["id"], appt["start_time"])
        and not has_booking_that_day(conn, appt["patient_id"], c["id"], appt["start_time"])
    ]


@router.post("/appointments/{appointment_id}/move", response_model=AppointmentOut)
def move_appointment(
    conn: DBSession,
    appointment_id: int,
    data: MoveAppointmentIn,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """Gives the appointment, at the same time, to another doctor who is
    free then. The reminder flags are reset, so the patient is reminded
    again with the new doctor's name (reminders.py)."""
    appt = load_upcoming_booking(conn, appointment_id)
    new = conn.execute(
        """
        SELECT u.id, u.full_name FROM users u JOIN doctors d ON d.user_id = u.id
        WHERE u.id = %s AND u.role = 'doctor' AND u.is_active
        """,
        (data.doctor_id,),
    ).fetchone()
    if new is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Doctor not found")
    if new["id"] == appt["doctor_id"]:
        raise HTTPException(status.HTTP_409_CONFLICT, "This is already the doctor")
    if not is_bookable_slot(conn, new["id"], appt["start_time"]):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "This doctor does not work at that time"
        )
    # One appointment per doctor per day, as in booking.
    lock_patient(conn, appt["patient_id"])
    if has_booking_that_day(conn, appt["patient_id"], new["id"], appt["start_time"]):
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "The patient already has an appointment with this doctor on this day",
        )
    try:
        conn.execute(
            """
            UPDATE appointments
            SET doctor_id = %s, reminder_sent = FALSE, reminder_2h_sent = FALSE
            WHERE id = %s
            """,
            (new["id"], appointment_id),
        )
    except errors.UniqueViolation:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "This doctor already has an appointment at that time"
        )
    log_access(conn, admin["id"], appt["patient_id"], "move_appointment", request,
               f"{show_time(appt['start_time'])}: Dr. {appt['doctor_name']} "
               f"→ Dr. {new['full_name']}")
    return conn.execute(APPOINTMENT_SELECT + " WHERE a.id = %s", (appointment_id,)).fetchone()


# ---------------- patient and caregiver accounts (Step 8E) ----------------

ADMIN_PATIENT_SELECT = (
    "SELECT " + SUMMARY_COLUMNS + """,
           p.is_archived, p.user_id, pu.is_active AS account_active,
           (SELECT count(*) FROM appointments a
            WHERE a.patient_id = p.id AND a.status = 'booked'
              AND a.start_time > now())::int AS upcoming_appointments
    FROM patients p
    JOIN users reg ON reg.id = p.registered_by
    LEFT JOIN users pu ON pu.id = p.user_id
""")


def load_admin_patient(conn: DB, patient_id: int) -> dict:
    patient = conn.execute(
        ADMIN_PATIENT_SELECT + " WHERE p.id = %s", (patient_id,)
    ).fetchone()
    if patient is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient not found")
    return patient


@router.get("/patients", response_model=list[AdminPatientOut])
def list_patients(
    conn: DBSession,
    q: str = Query("", max_length=100),
    archived: bool = Query(False, description="True: only archived records"),
    admin: dict = Depends(require_roles("admin")),
):
    """Every patient (with an account or a walk-in), searched by patient
    ID, name, phone or email. The phone and email of the login account are
    searched too: a phone-only patient may have no phone in the profile.
    Archived records are listed separately.
    At most 200 rows; searching narrows them down."""
    q = q.strip()
    digits = "".join(ch for ch in q if ch.isdigit())
    return conn.execute(
        ADMIN_PATIENT_SELECT
        + """
        WHERE p.is_archived = %(archived)s
          AND (%(q)s = ''
               OR p.patient_code ILIKE %(like)s
               OR p.full_name ILIKE %(like)s
               OR p.email ILIKE %(like)s
               OR pu.email ILIKE %(like)s
               OR (%(digits)s <> '' AND (p.phone LIKE %(digits_like)s
                                         OR pu.phone LIKE %(digits_like)s)))
        ORDER BY p.full_name
        LIMIT 200
        """,
        {"archived": archived, "q": q, "like": like_pattern(q),
         "digits": digits, "digits_like": f"%{digits}%"},
    ).fetchall()


@router.post("/patients/{patient_id}/archive", response_model=ArchivePatientOut)
def archive_patient(
    conn: DBSession,
    patient_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """FR-27: the record is archived, never deleted. Everything in it
    (visits, reports, logs) stays in the database, and only admins can
    still open it. To keep things consistent:
    - the patient's own login is turned off (they would only see "not found"),
    - their booked appointments still to come are cancelled, so doctors'
      days and reminders do not include them.
    Restore undoes the first two; cancelled appointments stay cancelled."""
    patient = load_admin_patient(conn, patient_id)
    if patient["is_archived"]:
        raise HTTPException(status.HTTP_409_CONFLICT, "This record is already archived")

    conn.execute(
        """
        UPDATE patients SET is_archived = TRUE, updated_at = now(), updated_by = %s
        WHERE id = %s
        """,
        (admin["id"], patient_id),
    )
    if patient["user_id"] is not None:
        conn.execute("UPDATE users SET is_active = FALSE WHERE id = %s", (patient["user_id"],))
    cancelled = conn.execute(
        """
        UPDATE appointments SET status = 'cancelled'
        WHERE patient_id = %s AND status = 'booked' AND start_time > now()
        """,
        (patient_id,),
    ).rowcount

    log_access(conn, admin["id"], patient_id, "archive_patient", request,
               f"{patient['patient_code']} {patient['full_name']}"
               + (f"; cancelled {cancelled} upcoming appointment"
                  f"{'' if cancelled == 1 else 's'}" if cancelled else ""))
    return {"patient": load_admin_patient(conn, patient_id),
            "cancelled_appointments": cancelled}


@router.post("/patients/{patient_id}/restore", response_model=AdminPatientOut)
def restore_patient(
    conn: DBSession,
    patient_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """Brings an archived record back: visible again to the patient, the
    doctors they have booked and approved caregivers, and the patient can
    log in again."""
    patient = load_admin_patient(conn, patient_id)
    if not patient["is_archived"]:
        raise HTTPException(status.HTTP_409_CONFLICT, "This record is not archived")

    conn.execute(
        """
        UPDATE patients SET is_archived = FALSE, updated_at = now(), updated_by = %s
        WHERE id = %s
        """,
        (admin["id"], patient_id),
    )
    if patient["user_id"] is not None:
        conn.execute("UPDATE users SET is_active = TRUE WHERE id = %s", (patient["user_id"],))
    log_access(conn, admin["id"], patient_id, "restore_patient", request,
               f"{patient['patient_code']} {patient['full_name']}")
    return load_admin_patient(conn, patient_id)


CAREGIVER_SELECT = """
    SELECT u.id, u.full_name, u.email, u.phone, u.is_active, u.created_at,
           (SELECT count(*) FROM caregiver_links l
            WHERE l.caregiver_id = u.id AND l.status = 'approved')::int
               AS approved_patients
    FROM users u
    WHERE u.role = 'caregiver'
"""


def load_caregiver(conn: DB, user_id: int) -> dict:
    row = conn.execute(CAREGIVER_SELECT + " AND u.id = %s", (user_id,)).fetchone()
    if row is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient or caregiver account not found")
    return row


@router.get("/caregivers", response_model=list[CaregiverAccountOut])
def list_caregivers(
    conn: DBSession,
    q: str = Query("", max_length=100),
    admin: dict = Depends(require_roles("admin")),
):
    """Caregiver accounts, so the admin can find one to edit, deactivate,
    set a new password or email, or remove from a patient."""
    q = q.strip()
    return conn.execute(
        CAREGIVER_SELECT + """
          AND (%(q)s = '' OR u.full_name ILIKE %(like)s OR u.email ILIKE %(like)s
               OR u.phone ILIKE %(like)s)
        ORDER BY u.full_name
        LIMIT 200
        """,
        {"q": q, "like": like_pattern(q)},
    ).fetchall()


@router.put("/caregivers/{user_id}", response_model=CaregiverAccountOut)
def update_caregiver(
    conn: DBSession,
    user_id: int,
    data: CaregiverUpdate,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """Corrects a caregiver's name and phone (added by request; FR-23 only
    covers staff). An account keeps an email or a phone to log in with."""
    old = load_caregiver(conn, user_id)
    if data.phone is None and old["email"] is None:
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST,
            "This account logs in with its phone, so it needs a phone number",
        )
    try:
        conn.execute(
            "UPDATE users SET full_name = %s, phone = %s WHERE id = %s",
            (data.full_name.strip(), data.phone, user_id),
        )
    except errors.UniqueViolation:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "An account with this email or phone already exists"
        )
    log_access(conn, admin["id"], None, "edit_caregiver", request,
               f"{old['full_name']}: "
               f"{describe_changes(old, data.model_dump()) or 'no changes'}")
    return load_caregiver(conn, user_id)


def set_caregiver_active(
    conn: DB, admin: dict, user_id: int, active: bool, request: Request
) -> dict:
    """Like staff (FR-23): login off or on, nothing deleted. A deactivated
    caregiver is logged out on their next request (get_current_user), and
    their patient links stay but cannot be used while they cannot log in."""
    caregiver = load_caregiver(conn, user_id)
    conn.execute("UPDATE users SET is_active = %s WHERE id = %s", (active, user_id))
    log_access(conn, admin["id"], None,
               "activate_caregiver" if active else "deactivate_caregiver", request,
               caregiver["full_name"])
    return load_caregiver(conn, user_id)


@router.post("/caregivers/{user_id}/deactivate", response_model=CaregiverAccountOut)
def deactivate_caregiver(
    conn: DBSession,
    user_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    return set_caregiver_active(conn, admin, user_id, False, request)


@router.post("/caregivers/{user_id}/activate", response_model=CaregiverAccountOut)
def activate_caregiver(
    conn: DBSession,
    user_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    return set_caregiver_active(conn, admin, user_id, True, request)


@router.get("/caregivers/{user_id}/links", response_model=list[CaregiverLinkOut])
def caregiver_links(
    conn: DBSession,
    user_id: int,
    admin: dict = Depends(require_roles("admin")),
):
    """The patients this caregiver manages (approved) or has asked to
    manage (pending), so the admin can remove one. Approved first."""
    found = conn.execute(
        "SELECT 1 FROM users WHERE id = %s AND role = 'caregiver'", (user_id,)
    ).fetchone()
    if found is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient or caregiver account not found")
    return conn.execute(
        LINK_SELECT
        + """
        WHERE l.caregiver_id = %s AND l.status IN ('approved', 'pending')
        ORDER BY l.status = 'approved' DESC, p.full_name
        """,
        (user_id,),
    ).fetchall()


@router.post("/caregiver-links/{link_id}/remove", response_model=CaregiverLinkOut)
def remove_caregiver_link(
    conn: DBSession,
    link_id: int,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """Sets an approved or pending link to 'removed' (never deleted, so
    the history stays). The caregiver loses access on their next request,
    because access.py reads the link status every time. Logged against
    the patient, so it shows in the record's activity history too."""
    link = conn.execute(
        """
        UPDATE caregiver_links SET status = 'removed', responded_at = now()
        WHERE id = %s AND status IN ('approved', 'pending')
        RETURNING id
        """,
        (link_id,),
    ).fetchone()
    if link is None:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND, "No approved or pending caregiver link with this id"
        )
    row = conn.execute(LINK_SELECT + " WHERE l.id = %s", (link_id,)).fetchone()
    who = row["caregiver_name"] + (f" ({row['relationship']})" if row["relationship"] else "")
    log_access(conn, admin["id"], row["patient_id"], "caregiver_link_removed", request,
               f"{who}, removed by an admin")
    return row


@router.post("/accounts/{user_id}/password", status_code=status.HTTP_204_NO_CONTENT)
def set_account_password(
    conn: DBSession,
    user_id: int,
    data: NewPassword,
    request: Request,
    admin: dict = Depends(require_roles("admin")),
):
    """A new password for a patient or caregiver account: for people with
    no email (phone-only accounts) who cannot use "Forgot password". It
    also lifts a lock from wrong passwords (FR-03). The admin gives the
    password to the person after checking who they are. Staff passwords
    use /admin/staff/{id}/password; admin accounts cannot be changed here."""
    account = conn.execute(
        """
        SELECT u.id, u.full_name, u.role, p.id AS patient_id
        FROM users u LEFT JOIN patients p ON p.user_id = u.id
        WHERE u.id = %s AND u.role IN ('patient', 'caregiver')
        """,
        (user_id,),
    ).fetchone()
    if account is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient or caregiver account not found")
    conn.execute(
        """
        UPDATE users
        SET password_hash = %s, failed_login_attempts = 0, locked_until = NULL
        WHERE id = %s
        """,
        (hash_password(data.new_password), user_id),
    )
    # A patient's row is linked to their record, so it shows in their
    # activity history; a caregiver's is an account action (patient NULL).
    log_access(conn, admin["id"], account["patient_id"], "set_account_password", request,
               f"{account['role']} {account['full_name']}")


@router.post("/accounts/{user_id}/email", status_code=status.HTTP_204_NO_CONTENT)
def set_account_email(
    conn: DBSession,
    user_id: int,
    data: AdminSetEmail,
    request: Request,
    background: BackgroundTasks,
    admin: dict = Depends(require_roles("admin")),
):
    """A new login email for a patient or caregiver who can no longer use
    the old one, after the admin has checked who they are. Counts as
    verified. The patient's profile email changes with it, and the old
    address is told (routers/auth.py)."""
    account = conn.execute(
        """
        SELECT u.id, u.full_name, u.role, u.email, p.id AS patient_id
        FROM users u LEFT JOIN patients p ON p.user_id = u.id
        WHERE u.id = %s AND u.role IN ('patient', 'caregiver')
        """,
        (user_id,),
    ).fetchone()
    if account is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient or caregiver account not found")
    apply_new_email(conn, user_id, data.email)
    log_access(conn, admin["id"], account["patient_id"], "set_account_email", request,
               f"{account['role']} {account['full_name']}: "
               f"{account['email'] or '(none)'} → {data.email}")
    tell_old_address(background, account["email"], data.email, account["full_name"])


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
