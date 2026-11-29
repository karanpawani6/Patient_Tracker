"""Who may open a patient record (NFR-03), and the access log (FR-25).

Every endpoint that reads or changes a patient record calls
open_patient_record() first. It loads the patient, checks the caller is
allowed to see them, and writes one row to access_logs.
"""

from datetime import date

from fastapi import HTTPException, Request, status

from db import DB


def log_access(
    conn: DB,
    user_id: int,
    patient_id: int | None,
    action: str,
    request: Request | None = None,
    details: str | None = None,
) -> None:
    ip = request.client.host if request and request.client else None
    conn.execute(
        """
        INSERT INTO access_logs (user_id, patient_id, action, details, ip_address)
        VALUES (%s, %s, %s, %s, %s)
        """,
        (user_id, patient_id, action, details, ip),
    )


def has_booked(conn: DB, patient_id: int, doctor_id: int) -> bool:
    """True if the patient has a non-cancelled appointment with the doctor."""
    return conn.execute(
        """
        SELECT 1 FROM appointments
        WHERE patient_id = %s AND doctor_id = %s AND status <> 'cancelled'
        LIMIT 1
        """,
        (patient_id, doctor_id),
    ).fetchone() is not None


def can_access_patient(conn: DB, user: dict, patient: dict) -> bool:
    """NFR-03: only the patient, a doctor the patient has booked, an
    approved caregiver and admins can see a record.

    A doctor gets access when the patient has an appointment with them
    that is not cancelled (booked, completed or missed). Until the patient
    books a doctor, that doctor cannot open the record at all; if the only
    booking is cancelled, the access goes again. (Step 8D: patients choose
    their doctor, there is no assignment by the admin.)"""
    role = user["role"]
    if role == "admin":
        return True
    if role == "patient":
        return patient["user_id"] == user["id"]
    if role == "doctor":
        return has_booked(conn, patient["id"], user["id"])
    if role == "caregiver":
        link = conn.execute(
            """
            SELECT 1 FROM caregiver_links
            WHERE caregiver_id = %s AND patient_id = %s AND status = 'approved'
            """,
            (user["id"], patient["id"]),
        ).fetchone()
        return link is not None
    return False


def open_patient_record(
    conn: DB,
    user: dict,
    patient_id: int,
    action: str,
    request: Request | None = None,
    details: str | None = None,
    log: bool = True,
) -> dict:
    """Load a patient the caller may access, logging the access.

    Raises 404 if the patient does not exist (or is archived, for
    non-admins) and 403 if the caller has no right to it. A refused
    attempt is logged too, and committed before raising, because get_db
    rolls back everything when a request raises.

    log=False: a successful access is not logged here, because the caller
    logs it after the change, when it knows what changed. Refused attempts
    are always logged.
    """
    patient = conn.execute(
        "SELECT * FROM patients WHERE id = %s", (patient_id,)
    ).fetchone()

    if patient is None or (patient["is_archived"] and user["role"] != "admin"):
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient not found")

    if not can_access_patient(conn, user, patient):
        log_access(conn, user["id"], patient_id, f"denied:{action}", request, details)
        conn.commit()
        raise HTTPException(
            status.HTTP_403_FORBIDDEN, "You do not have access to this patient"
        )

    # FR-27: an archived record (only admins get this far) can be read but
    # not changed. Every read action is named view_..., so anything else is
    # a change: adding entries, uploading, booking, rating.
    if patient["is_archived"] and not action.startswith("view_"):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "This record is archived. Restore it to make changes."
        )

    if log:
        log_access(conn, user["id"], patient_id, action, request, details)
    return patient


def refuse_doctor(
    conn: DB,
    user: dict,
    patient_id: int,
    action: str,
    request: Request | None,
    message: str,
) -> None:
    """Things a doctor may not do on a record they can open:
    edit the personal details (they belong to the patient, FR-05) and
    remove health entries or reports. Doctors may still add and edit
    conditions, allergies and medications, and upload reports.

    Called after open_patient_record. Logged as a refused attempt and
    committed before raising, like open_patient_record does."""
    if user["role"] != "doctor":
        return
    log_access(conn, user["id"], patient_id, f"denied:{action}", request)
    conn.commit()
    raise HTTPException(status.HTTP_403_FORBIDDEN, message)


def _show(value) -> str:
    if value is None or value == "":
        return "(empty)"
    if isinstance(value, date):
        return value.isoformat()
    return str(value)


def describe_changes(old: dict, new: dict) -> str | None:
    """Describe the fields in `new` whose value differs from `old`, e.g.
    "dose: 5 mg → 10 mg; notes: (empty) → after meals". None if nothing changed.
    Used in access_logs.details so the activity history shows what an edit
    actually changed, not only that something was edited."""
    parts = [
        f"{key.replace('_', ' ')}: {_show(old.get(key))} → {_show(value)}"
        for key, value in new.items()
        if _show(old.get(key)) != _show(value)
    ]
    return "; ".join(parts) or None
