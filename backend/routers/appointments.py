"""Appointments, E4 (FR-18, FR-19, FR-20).

    GET  /doctors                              every active doctor, with hours (Step 8D)
    GET  /doctors/{id}/slots?day=YYYY-MM-DD    a doctor's free slots that day
    GET  /patients/{id}/appointments           the patient's appointments
    POST /patients/{id}/appointments           book a slot with any doctor (FR-18)
    POST /appointments/{id}/cancel             cancel a booked appointment (FR-18)
    GET  /doctor/appointments?day=...          a doctor's day in time order (FR-19)
    GET  /reminders?within_hours=24            appointments soon, for reminders (FR-20)

Step 8D: the patient chooses the doctor. Patients see every doctor's
profile and working hours, pick one, and book a free slot. Booking a doctor
is also what lets that doctor open the patient's record (access.has_booked).
The rules for when a doctor can be booked (working hours, leave, slots) are
in schedule.py, shared with the admin's "move appointment".

Who books: the patient, an approved caregiver, a receptionist (US-13) or an
admin. Doctors see their own day.
"""

from datetime import date, datetime, time, timedelta

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query, Request, status
from psycopg import errors

from access import log_access, open_patient_record
from db import DB, DBSession
from deps import get_current_user, require_roles
from mailer import send_email
from reminders import PATIENT_EMAILS, when_text
from schedule import (
    BOOK_AHEAD_DAYS,
    CLINIC_TZ,
    SLOT_MINUTES,
    clinic_today,
    free_slots,
    has_booking_that_day,
    is_bookable_slot,
    load_doctor,
    lock_patient,
    on_leave,
    show_time,
    working_hours,
)
from schemas import AppointmentIn, AppointmentOut, DoctorPublic, SlotsOut

router = APIRouter(tags=["Appointments"])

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


# ---------------- doctors and their free slots (Step 8D) ----------------

@router.get("/doctors", response_model=list[DoctorPublic])
def list_doctors(
    conn: DBSession,
    user: dict = Depends(get_current_user),
):
    """Every active doctor with a complete profile: name, specialization,
    licence, weekly working hours and leave that has not ended yet. No
    email or phone. Any logged-in user may see it."""
    doctors = conn.execute(
        """
        SELECT u.id, u.full_name, d.specialization, d.license_number,
               COALESCE((
                   SELECT json_agg(json_build_object(
                              'weekday', s.weekday, 'start_time', s.start_time,
                              'end_time', s.end_time) ORDER BY s.weekday)
                   FROM doctor_schedules s WHERE s.doctor_id = u.id
               ), '[]') AS hours,
               COALESCE((
                   SELECT json_agg(json_build_object(
                              'start_date', l.start_date, 'end_date', l.end_date)
                              ORDER BY l.start_date)
                   FROM doctor_leaves l
                   WHERE l.doctor_id = u.id AND NOT l.is_archived
                     AND l.end_date >= %s
               ), '[]') AS upcoming_leaves
        FROM users u JOIN doctors d ON d.user_id = u.id
        WHERE u.role = 'doctor' AND u.is_active
        ORDER BY d.specialization, u.full_name
        """,
        (clinic_today(),),
    ).fetchall()
    return doctors


@router.get("/doctors/{doctor_id}/slots", response_model=SlotsOut)
def doctor_slots(
    conn: DBSession,
    doctor_id: int,
    day: date,
    user: dict = Depends(get_current_user),
):
    """The doctor's hours that day and the slots still free."""
    doctor = load_doctor(conn, doctor_id)
    if doctor is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Doctor not found")
    today = clinic_today()
    if not today <= day <= today + timedelta(days=BOOK_AHEAD_DAYS):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT,
            f"Choose a day between today and {BOOK_AHEAD_DAYS} days ahead",
        )
    hours = working_hours(conn, doctor_id, day)
    return {
        "doctor_id": doctor_id,
        "doctor_name": doctor["full_name"],
        "day": day,
        "slot_minutes": SLOT_MINUTES,
        "start_time": hours[0] if hours else None,
        "end_time": hours[1] if hours else None,
        "on_leave": on_leave(conn, doctor_id, day),
        "free": free_slots(conn, doctor_id, day),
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
    """FR-18, US-05, US-13: with any doctor the booker chooses (Step 8D)."""
    open_for_booking(conn, user, patient_id, "book_appointment", request, log=False)
    doctor = load_doctor(conn, data.doctor_id)
    if doctor is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Doctor not found")

    if data.start_time.tzinfo is None:
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "The start time must include a time zone"
        )
    start = data.start_time.astimezone(CLINIC_TZ)
    # Inside the doctor's working hours, not on leave, not past (schedule.py).
    if not is_bookable_slot(conn, doctor["id"], start):
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, "This is not a bookable time slot"
        )

    # One appointment per doctor per day for each patient. The lock makes
    # a second request for this patient wait until this one has finished.
    lock_patient(conn, patient_id)
    if has_booking_that_day(conn, patient_id, doctor["id"], start):
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "The patient already has an appointment with this doctor on this day",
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
    background: BackgroundTasks,
    user: dict = Depends(get_current_user),
):
    """FR-18. Only an upcoming, booked appointment can be cancelled. The row
    stays (status 'cancelled'), and the slot becomes free again (the
    no-double-booking rule ignores cancelled rows).

    When an admin cancels, the patient did not do it themselves, so they
    and their approved caregivers are told by email. The in-app banner and
    the phone's reminders drop the appointment by themselves, because they
    only show booked ones."""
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

    if user["role"] == "admin":
        emails = conn.execute(
            "SELECT " + PATIENT_EMAILS + " AS emails FROM patients p WHERE p.id = %s",
            (appt["patient_id"],),
        ).fetchone()["emails"]
        when = when_text(appt["start_time"])
        for email in emails:
            background.add_task(
                notify_cancelled, email,
                "Your appointment has been cancelled",
                f"Hello,\n\n"
                f"The appointment of {appt['patient_name']} with Dr. "
                f"{appt['doctor_name']} on {when} (Pakistan time) has been "
                f"cancelled by the clinic.\n\n"
                f"Please book a new time in Patient Tracker, or contact the "
                f"reception.\n\nPatient Tracker",
            )

    return conn.execute(APPOINTMENT_SELECT + " WHERE a.id = %s", (appointment_id,)).fetchone()


def notify_cancelled(to: str, subject: str, body: str) -> None:
    """Runs after the reply. A failed email must not undo the cancel."""
    try:
        send_email(to, subject, body)
    except Exception as e:
        print(f"Cancellation email to {to} failed: {e}", flush=True)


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
    within_hours: int = Query(24, ge=1, le=24 * 60),
):
    """FR-20, US-06: booked appointments of the patient (their own) or of a
    caregiver's approved patients that start within `within_hours`, soonest
    first. The banner uses the default 24 hours. The Android app asks for
    the next 60 days (Step 9F) and sets phone notifications 24 h and 2 h
    before each one. (The email reminder is sent by reminders.py.)
    Not written to access_logs: the app asks for this every few minutes,
    and it shows only the time and the doctor, which the user may see
    anyway."""
    return conn.execute(
        APPOINTMENT_SELECT
        + """
        WHERE a.status = 'booked'
          AND a.start_time > now()
          AND a.start_time <= now() + make_interval(hours => %(hours)s)
          AND (p.user_id = %(me)s
               OR EXISTS (SELECT 1 FROM caregiver_links cl
                          WHERE cl.patient_id = a.patient_id
                            AND cl.caregiver_id = %(me)s
                            AND cl.status = 'approved'))
          AND NOT p.is_archived
        ORDER BY a.start_time
        """,
        {"me": user["id"], "hours": within_hours},
    ).fetchall()
