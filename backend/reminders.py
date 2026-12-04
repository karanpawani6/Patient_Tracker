"""Appointment reminders by email, FR-20 (US-06).

Two reminders per appointment: one 24 hours before and one 2 hours before.

A background thread, started with the server (main.py lifespan), checks
every REMINDER_CHECK_SECONDS (default 5 minutes) for booked appointments
that need a reminder, and emails the patient and their approved caregivers.

    2-hour reminder:  starts within 2 hours, reminder_2h_sent is FALSE
    24-hour reminder: starts within 24 hours (but not within 2),
                      reminder_sent is FALSE

The 2-hour check runs first and marks BOTH flags, so an appointment booked
less than 2 hours ahead gets one email, not two at once. One booked, say,
10 hours ahead gets the 24-hour reminder at the next check and the 2-hour
reminder later.

At most once: the appointments are first marked as reminded and committed,
and only then are the emails sent. If the server restarts or two servers
run at once, nobody gets the same reminder twice (FOR UPDATE SKIP LOCKED:
a second server skips rows the first is handling). The price is that if
sending fails, it is not retried; the error is printed in the server
terminal.

A walk-in with no email gets no email (the reception reminds them).
The app also shows a reminder banner (GET /reminders in
routers/appointments.py). Notifications on the Android phone itself come
in Step 9.
"""

import os
import threading
from datetime import datetime
from zoneinfo import ZoneInfo

from db import DB, pool
from mailer import send_email
from schedule import clock

CLINIC_TZ = ZoneInfo("Asia/Karachi")
CHECK_SECONDS = int(os.getenv("REMINDER_CHECK_SECONDS", "300"))

# Everyone to tell about a patient's appointment (`p` is the patients row):
# the patient's account email, else the profile email, and every approved
# caregiver, duplicates removed. Also used when an admin cancels a booking
# (routers/appointments.py).
PATIENT_EMAILS = """
              ARRAY(
                  SELECT DISTINCT email FROM (
                      SELECT COALESCE(
                          (SELECT email FROM users WHERE id = p.user_id),
                          p.email
                      ) AS email
                      UNION
                      SELECT cu.email
                      FROM caregiver_links cl
                      JOIN users cu ON cu.id = cl.caregiver_id
                      WHERE cl.patient_id = p.id AND cl.status = 'approved'
                        AND cu.is_active
                  ) emails
                  WHERE email IS NOT NULL
              )
"""

# What every claim returns: the appointment, and everyone to email.
RETURNING = """
    RETURNING a.id, a.start_time, a.reason,
              p.full_name AS patient_name, du.full_name AS doctor_name,
""" + PATIENT_EMAILS + """ AS emails
"""

CLAIM_2H = """
    WITH due AS (
        SELECT id FROM appointments
        WHERE status = 'booked' AND NOT reminder_2h_sent
          AND start_time > now()
          AND start_time <= now() + interval '2 hours'
        FOR UPDATE SKIP LOCKED
    )
    UPDATE appointments a SET reminder_2h_sent = TRUE, reminder_sent = TRUE
    FROM due, patients p, users du
    WHERE a.id = due.id AND p.id = a.patient_id AND du.id = a.doctor_id
""" + RETURNING

CLAIM_24H = """
    WITH due AS (
        SELECT id FROM appointments
        WHERE status = 'booked' AND NOT reminder_sent
          AND start_time > now() + interval '2 hours'
          AND start_time <= now() + interval '24 hours'
        FOR UPDATE SKIP LOCKED
    )
    UPDATE appointments a SET reminder_sent = TRUE
    FROM due, patients p, users du
    WHERE a.id = due.id AND p.id = a.patient_id AND du.id = a.doctor_id
""" + RETURNING


def when_text(moment: datetime) -> str:
    """'Mon 30 Nov 2026 at 10:30 AM' in clinic time."""
    local = moment.astimezone(CLINIC_TZ)
    return f"{local:%a} {local.day} {local:%b %Y} at {clock(local)}"


def claim_due_reminders(conn: DB) -> list[dict]:
    """Marks the appointments that need a reminder now as reminded, and
    returns them, each with "kind" ("2h" or "24h") and everyone to email.
    The caller commits, then sends."""
    soon = [{**row, "kind": "2h"} for row in conn.execute(CLAIM_2H).fetchall()]
    tomorrow = [{**row, "kind": "24h"} for row in conn.execute(CLAIM_24H).fetchall()]
    return soon + tomorrow


def reminder_text(appt: dict) -> tuple[str, str]:
    when = when_text(appt["start_time"])
    if appt["kind"] == "2h":
        subject = f"Reminder: appointment in about 2 hours ({when})"
        lead = "in about 2 hours"
    else:
        subject = f"Reminder: appointment on {when}"
        lead = "within the next 24 hours"
    body = (
        f"Hello,\n\n"
        f"This is a reminder that {appt['patient_name']} has an appointment "
        f"{lead}, with Dr. {appt['doctor_name']} on {when} (Pakistan time).\n"
        + (f"Reason: {appt['reason']}\n" if appt["reason"] else "")
        + "\nIf you cannot come, please cancel it in Patient Tracker so the "
        "time can be given to another patient.\n\nPatient Tracker"
    )
    return subject, body


def send_due_reminders() -> int:
    """One check. Returns how many reminders were sent."""
    with pool.connection() as conn:
        due = claim_due_reminders(conn)
    # Leaving the `with` block committed: these are now marked as reminded.
    for appt in due:
        subject, body = reminder_text(appt)
        for email in appt["emails"]:
            try:
                send_email(email, subject, body)
            except Exception as e:  # one failed email must not stop the rest
                print(f"Reminder for appointment {appt['id']} to {email} failed: {e}",
                      flush=True)
    return len(due)


class ReminderThread:
    """Runs send_due_reminders() now and then every CHECK_SECONDS until
    stop() is called (when the server shuts down)."""

    def __init__(self) -> None:
        self._stop = threading.Event()
        self._thread = threading.Thread(target=self._run, name="reminders", daemon=True)

    def start(self) -> None:
        self._thread.start()

    def stop(self) -> None:
        self._stop.set()
        self._thread.join(timeout=10)

    def _run(self) -> None:
        while not self._stop.is_set():
            try:
                send_due_reminders()
            except Exception as e:  # e.g. the database is briefly unreachable
                print(f"Reminder check failed: {e}", flush=True)
            self._stop.wait(CHECK_SECONDS)
