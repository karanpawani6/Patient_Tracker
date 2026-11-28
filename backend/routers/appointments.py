"""Appointments, E4 (FR-18, FR-19).

    GET  /patients/{id}/slots?day=YYYY-MM-DD   free slots of the patient's doctor
    GET  /patients/{id}/appointments           the patient's appointments
    POST /patients/{id}/appointments           book a slot (FR-18)
    POST /appointments/{id}/cancel             cancel a booked appointment (FR-18)
    GET  /doctor/appointments?day=...          a doctor's day in time order (FR-19)
    GET  /reminders                            appointments in the next 24 hours (FR-20)

Slots: the day is cut into SLOT_MINUTES pieces between DAY_START and
DAY_END on WORK_DAYS, in the clinic's time zone. An appointment always
starts on a slot, so two bookings of the same slot have the same
(doctor_id, start_time), and the unique index appointments_no_double_booking
(001_schema.sql) rejects the second one, even if both arrive at the same
moment. Cancelled appointments are left out of that index, so a cancelled
slot can be booked again.

Who: the patient, an approved caregiver, a receptionist (US-13) or an admin
books with the patient's assigned doctor: only that doctor may open the
record (NFR-03). Doctors see their own day.
"""

from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from psycopg import errors

from access import log_access, open_patient_record
from db import DB, DBSession
from deps import get_current_user, require_roles
from schemas import AppointmentIn, AppointmentOut, SlotsOut

router = APIRouter(tags=["Appointments"])

CLINIC_TZ = ZoneInfo("Asia/Karachi")
SLOT_MINUTES = 30
DAY_START = time(9, 0)
DAY_END = time(17, 0)
WORK_DAYS = {0, 1, 2, 3, 4, 5}  # Monday = 0 ... Saturday = 5
BOOK_AHEAD_DAYS = 60

APPOINTMENT_SELECT = """
    SELECT a.id, a.patient_id, p.patient_code, p.full_name AS patient_name,
           a.doctor_id, du.full_name AS doctor_name,
           a.start_time, a.end_time, a.status, a.reason,
           bu.full_name AS booked_by_name, a.created_at
    FROM appointments a
    JOIN patients p ON p.id = a.patient_id
    JOIN users du ON du.id = a.doctor_id
    JOIN users bu ON bu.id = a.booked_by
"""


# ---------------- helpers ----------------

def clinic_today() -> date:
    return datetime.now(CLINIC_TZ).date()


def day_slots(day: date) -> list[datetime]:
    """All slot start times of one day, free or not."""
    if day.weekday() not in WORK_DAYS:
        return []
    slots = []
    current = datetime.combine(day, DAY_START, CLINIC_TZ)
    end = datetime.combine(day, DAY_END, CLINIC_TZ)
    while current + timedelta(minutes=SLOT_MINUTES) <= end:
        slots.append(current)
        current += timedelta(minutes=SLOT_MINUTES)
    return slots


def show_time(moment: datetime) -> str:
    """'Mon 1 Dec 2026, 10:30' in clinic time, for the activity history."""
    local = moment.astimezone(CLINIC_TZ)
    return local.strftime("%a %d %b %Y, %H:%M").replace(" 0", " ")


def open_for_booking(
    conn: DB, user: dict, patient_id: int, action: str, request: Request, log: bool = True
) -> dict:
    """Who may see and book a patient's appointments: the patient, an
    approved caregiver and admins (the usual record check), and any
    receptionist (US-13), who only gets the patient row, not the record."""
    if user["role"] == "receptionist":
        patient = conn.execute(
            "SELECT * FROM patients WHERE id = %s AND NOT is_archived", (patient_id,)
        ).fetchone()
        if patient is None:
            raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient not found")
        if log:
            log_access(conn, user["id"], patient_id, action, request)
        return patient
    if user["role"] not in ("patient", "caregiver", "admin"):
        raise HTTPException(status.HTTP_403_FORBIDDEN, "You do not have permission to do this")
    return open_patient_record(conn, user, patient_id, action, request, log=log)


def assigned_doctor(conn: DB, patient: dict) -> dict:
    if patient["assigned_doctor_id"] is None:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "No doctor is assigned to this patient yet. An admin assigns doctors.",
        )
    doctor = conn.execute(
        "SELECT id, full_name, is_active FROM users WHERE id = %s",
        (patient["assigned_doctor_id"],),
    ).fetchone()
    if not doctor["is_active"]:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "The patient's doctor is not available. Ask an admin to assign another.",
        )
    return doctor


def taken_starts(conn: DB, doctor_id: int, day: date) -> set[datetime]:
    start = datetime.combine(day, time(0, 0), CLINIC_TZ)
    rows = conn.execute(
        """
        SELECT start_time FROM appointments
        WHERE doctor_id = %s AND status <> 'cancelled'
          AND start_time >= %s AND start_time < %s
        """,
        (doctor_id, start, start + timedelta(days=1)),
    ).fetchall()
    return {row["start_time"] for row in rows}


# ---------------- endpoints ----------------

@router.get("/patients/{patient_id}/slots", response_model=SlotsOut)
def free_slots(
    conn: DBSession,
    patient_id: int,
    request: Request,
    day: date,
    user: dict = Depends(get_current_user),
):
    patient = open_for_booking(conn, user, patient_id, "view_slots", request, log=False)
    doctor = assigned_doctor(conn, patient)
    today = clinic_today()
    if not today <= day <= today + timedelta(days=BOOK_AHEAD_DAYS):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT,
            f"Choose a day between today and {BOOK_AHEAD_DAYS} days ahead",
        )
    taken = taken_starts(conn, doctor["id"], day)
    now = datetime.now(CLINIC_TZ)
    return {
        "doctor_id": doctor["id"],
        "doctor_name": doctor["full_name"],
        "day": day,
        "slot_minutes": SLOT_MINUTES,
        "free": [s for s in day_slots(day) if s > now and s not in taken],
    }


@router.get("/patients/{patient_id}/appointments", response_model=list[AppointmentOut])
def list_patient_appointments(
    conn: DBSession,
    patient_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    open_for_booking(conn, user, patient_id, "view_appointments", request)
    return conn.execute(
        APPOINTMENT_SELECT + " WHERE a.patient_id = %s ORDER BY a.start_time DESC LIMIT 200",
        (patient_id,),
    ).fetchall()


@router.post(
    "/patients/{patient_id}/appointments",
    response_model=AppointmentOut,
    status_code=status.HTTP_201_CREATED,
)
def book_appointment(
    conn: DBSession,
    patient_id: int,
    data: AppointmentIn,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """FR-18, US-05, US-13."""
    patient = open_for_booking(conn, user, patient_id, "book_appointment", request, log=False)
    doctor = assigned_doctor(conn, patient)

    if data.start_time.tzinfo is None:
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "The start time must include a time zone"
        )
    start = data.start_time.astimezone(CLINIC_TZ)
    today = clinic_today()
    if (
        start not in day_slots(start.date())
        or start <= datetime.now(CLINIC_TZ)
        or start.date() > today + timedelta(days=BOOK_AHEAD_DAYS)
    ):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "This is not a bookable time slot"
        )

    # The same patient cannot be in two places at once.
    clash = conn.execute(
        """
        SELECT 1 FROM appointments
        WHERE patient_id = %s AND start_time = %s AND status = 'booked'
        """,
        (patient_id, start),
    ).fetchone()
    if clash:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "The patient already has an appointment at this time"
        )

    try:
        new_id = conn.execute(
            """
            INSERT INTO appointments (patient_id, doctor_id, start_time, end_time,
                                      reason, booked_by)
            VALUES (%s, %s, %s, %s, %s, %s)
            RETURNING id
            """,
            (patient_id, doctor["id"], start, start + timedelta(minutes=SLOT_MINUTES),
             data.reason or None, user["id"]),
        ).fetchone()["id"]
    except errors.UniqueViolation:
        # appointments_no_double_booking: someone booked it a moment ago.
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "Sorry, this slot was just booked by someone else. Choose another.",
        )

    log_access(conn, user["id"], patient_id, "book_appointment", request,
               f"{show_time(start)} with Dr. {doctor['full_name']}")
    return conn.execute(APPOINTMENT_SELECT + " WHERE a.id = %s", (new_id,)).fetchone()


@router.post("/appointments/{appointment_id}/cancel", response_model=AppointmentOut)
def cancel_appointment(
    conn: DBSession,
    appointment_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """FR-18. Only an upcoming, booked appointment can be cancelled. The row
    stays (status 'cancelled'), and the slot becomes free again."""
    appt = conn.execute(
        APPOINTMENT_SELECT + " WHERE a.id = %s", (appointment_id,)
    ).fetchone()
    if appt is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Appointment not found")
    open_for_booking(conn, user, appt["patient_id"], "cancel_appointment", request, log=False)

    updated = conn.execute(
        """
        UPDATE appointments SET status = 'cancelled'
        WHERE id = %s AND status = 'booked' AND start_time > now()
        RETURNING id
        """,
        (appointment_id,),
    ).fetchone()
    if updated is None:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "Only upcoming booked appointments can be cancelled"
        )

    log_access(conn, user["id"], appt["patient_id"], "cancel_appointment", request,
               f"{show_time(appt['start_time'])} with Dr. {appt['doctor_name']}")
    return conn.execute(APPOINTMENT_SELECT + " WHERE a.id = %s", (appointment_id,)).fetchone()


@router.get("/doctor/appointments", response_model=list[AppointmentOut])
def doctor_day(
    conn: DBSession,
    day: date | None = Query(None, description="Default: today"),
    user: dict = Depends(require_roles("doctor")),
):
    """FR-19, US-18: the doctor's appointments for one day, in time order.
    Cancelled ones are left out."""
    day = day or clinic_today()
    start = datetime.combine(day, time(0, 0), CLINIC_TZ)
    return conn.execute(
        APPOINTMENT_SELECT
        + """
        WHERE a.doctor_id = %s AND a.status <> 'cancelled'
          AND a.start_time >= %s AND a.start_time < %s
        ORDER BY a.start_time
        """,
        (user["id"], start, start + timedelta(days=1)),
    ).fetchall()


@router.get("/reminders", response_model=list[AppointmentOut])
def my_reminders(
    conn: DBSession,
    user: dict = Depends(require_roles("patient", "caregiver")),
):
    """FR-20, US-06: the reminder banner in the app. Booked appointments in
    the next 24 hours of the patient (their own) or of a caregiver's
    approved patients, soonest first. (The email reminder is sent by
    reminders.py.) Not written to access_logs: the app asks for this every
    few minutes, and it shows only the time and the doctor, which the user
    may see anyway."""
    return conn.execute(
        APPOINTMENT_SELECT
        + """
        WHERE a.status = 'booked'
          AND a.start_time > now()
          AND a.start_time <= now() + interval '24 hours'
          AND (p.user_id = %(me)s
               OR EXISTS (SELECT 1 FROM caregiver_links cl
                          WHERE cl.patient_id = a.patient_id
                            AND cl.caregiver_id = %(me)s
                            AND cl.status = 'approved'))
          AND NOT p.is_archived
        ORDER BY a.start_time
        """,
        {"me": user["id"]},
    ).fetchall()
