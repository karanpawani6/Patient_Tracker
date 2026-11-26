"""Who may open a patient record (NFR-03), and the access log (FR-25).

Every endpoint that reads or changes a patient record calls
open_patient_record() first. It loads the patient, checks the caller is
allowed to see them, and writes one row to access_logs.
"""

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


def can_access_patient(conn: DB, user: dict, patient: dict) -> bool:
    """NFR-03: only the patient, their assigned doctor, an approved
    caregiver and admins can see a record."""
    role = user["role"]
    if role == "admin":
        return True
    if role == "patient":
        return patient["user_id"] == user["id"]
    if role == "doctor":
        return patient["assigned_doctor_id"] == user["id"]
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
) -> dict:
    """Load a patient the caller may access, logging the access.

    Raises 404 if the patient does not exist (or is archived, for
    non-admins) and 403 if the caller has no right to it. A refused
    attempt is logged too, and committed before raising, because get_db
    rolls back everything when a request raises.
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

    log_access(conn, user["id"], patient_id, action, request, details)
    return patient
