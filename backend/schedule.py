"""When a doctor can be booked (Step 8D): working hours, leave and slots.

Used by booking (routers/appointments.py) and by the admin moving an
affected appointment to another doctor (routers/admin.py), so both follow
exactly the same rules.

- Each doctor has working hours per day of the week (doctor_schedules,
  set by the admin). No row for a day = not working that day.
- A doctor on leave (doctor_leaves, not archived) works on none of those days.
- A deactivated doctor cannot be booked at all.
- The working hours are cut into SLOT_MINUTES pieces in the clinic's time
  zone. An appointment always starts on a slot, so two bookings of the same
  slot have the same (doctor_id, start_time) and the unique index
  appointments_no_double_booking (001_schema.sql) rejects the second one.
"""

from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

from db import DB

CLINIC_TZ = ZoneInfo("Asia/Karachi")
SLOT_MINUTES = 30
BOOK_AHEAD_DAYS = 60
WEEKDAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]


def clinic_today() -> date:
    return datetime.now(CLINIC_TZ).date()


def clock(moment: datetime | time) -> str:
    """'9:30 AM' / '5:00 PM': the 12-hour time people read. (The API and
    the database keep 24-hour times; this is only for text people see.)"""
    hour = moment.hour % 12 or 12
    return f"{hour}:{moment.minute:02d} {'AM' if moment.hour < 12 else 'PM'}"


def show_time(moment: datetime) -> str:
    """'Mon 1 Dec 2026, 10:30 AM' in clinic time, for the activity history."""
    local = moment.astimezone(CLINIC_TZ)
    return f"{local:%a} {local.day} {local:%b %Y}, {clock(local)}"


def working_hours(conn: DB, doctor_id: int, day: date) -> tuple[time, time] | None:
    row = conn.execute(
        """
        SELECT start_time, end_time FROM doctor_schedules
        WHERE doctor_id = %s AND weekday = %s
        """,
        (doctor_id, day.weekday()),
    ).fetchone()
    return (row["start_time"], row["end_time"]) if row else None


def on_leave(conn: DB, doctor_id: int, day: date) -> bool:
    return conn.execute(
        """
        SELECT 1 FROM doctor_leaves
        WHERE doctor_id = %s AND NOT is_archived
          AND start_date <= %s AND end_date >= %s
        """,
        (doctor_id, day, day),
    ).fetchone() is not None


def day_slots(conn: DB, doctor_id: int, day: date) -> list[datetime]:
    """Every slot start of the doctor's working hours that day, free or not.
    Empty on a day off or a leave day."""
    hours = working_hours(conn, doctor_id, day)
    if hours is None or on_leave(conn, doctor_id, day):
        return []
    current = datetime.combine(day, hours[0], CLINIC_TZ)
    end = datetime.combine(day, hours[1], CLINIC_TZ)
    slots = []
    while current + timedelta(minutes=SLOT_MINUTES) <= end:
        slots.append(current)
        current += timedelta(minutes=SLOT_MINUTES)
    return slots


def taken_starts(conn: DB, doctor_id: int, day: date) -> set[datetime]:
    """Slot starts the doctor already has a (not cancelled) appointment at."""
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


def free_slots(conn: DB, doctor_id: int, day: date) -> list[datetime]:
    """Slots of that day still free and not in the past."""
    taken = taken_starts(conn, doctor_id, day)
    now = datetime.now(CLINIC_TZ)
    return [s for s in day_slots(conn, doctor_id, day) if s > now and s not in taken]


def load_doctor(conn: DB, doctor_id: int) -> dict | None:
    """An active doctor with a complete doctor profile, or None."""
    return conn.execute(
        """
        SELECT u.id, u.full_name, d.specialization
        FROM users u JOIN doctors d ON d.user_id = u.id
        WHERE u.id = %s AND u.role = 'doctor' AND u.is_active
        """,
        (doctor_id,),
    ).fetchone()


def is_bookable_slot(conn: DB, doctor_id: int, start: datetime) -> bool:
    """A slot start inside the doctor's working hours, not on leave, in the
    future and at most BOOK_AHEAD_DAYS ahead. (Whether it is free is left
    to the unique index, so two people booking at once cannot both win.)"""
    start = start.astimezone(CLINIC_TZ)
    return (
        start > datetime.now(CLINIC_TZ)
        and start.date() <= clinic_today() + timedelta(days=BOOK_AHEAD_DAYS)
        and start in day_slots(conn, doctor_id, start.date())
    )


def has_booking_that_day(conn: DB, patient_id: int, doctor_id: int, start: datetime) -> bool:
    """True if the patient already has a (not cancelled) appointment with
    this doctor on the same clinic day: one booking per doctor per day.
    Callers lock the patient's row first (lock_patient), so two requests
    sent at the same moment cannot both pass this check."""
    day_start = datetime.combine(start.astimezone(CLINIC_TZ).date(), time(0, 0), CLINIC_TZ)
    return conn.execute(
        """
        SELECT 1 FROM appointments
        WHERE patient_id = %s AND doctor_id = %s AND status <> 'cancelled'
          AND start_time >= %s AND start_time < %s
        """,
        (patient_id, doctor_id, day_start, day_start + timedelta(days=1)),
    ).fetchone() is not None


def lock_patient(conn: DB, patient_id: int) -> None:
    """Hold the patient's row until this request commits. A second booking
    for the same patient waits here, then sees the first one."""
    conn.execute("SELECT 1 FROM patients WHERE id = %s FOR UPDATE", (patient_id,))
