"""Activity history of a patient record (FR-08, FR-25).

    GET /patients/{id}/activity    every change, newest first, with who and when

Views and refused attempts are logged too (FR-25) but not listed here;
the admin log viewer (Step 8, FR-26) shows those.

Everything comes from access_logs, which is append-only (a trigger blocks
UPDATE and DELETE), so the history cannot be rewritten afterwards. Each row
already holds who (user_id), when (created_at), what (action) and the
details (the entry's name, or "dose: 5 mg → 10 mg" for an edit). This file
only turns the action codes into sentences.

Anyone who may open the record may see its history (NFR-03).
"""

from fastapi import APIRouter, Depends, Query, Request

from access import open_patient_record
from db import DBSession
from deps import get_current_user
from schemas import ActivityOut

router = APIRouter(prefix="/patients", tags=["Activity"])

# Action code (as written by the routers) -> what the person did.
DESCRIPTIONS = {
    "create_profile": "created the patient profile",
    "register_walk_in": "registered the patient at reception",
    "update_profile": "updated the profile",
    "add_conditions": "added a medical condition",
    "edit_conditions": "edited a medical condition",
    "archive_conditions": "removed a medical condition",
    "add_allergies": "added an allergy",
    "edit_allergies": "edited an allergy",
    "archive_allergies": "removed an allergy",
    "add_medications": "added a medication",
    "edit_medications": "edited a medication",
    "archive_medications": "removed a medication",
    "add_visit": "added a visit",
    "book_appointment": "booked an appointment",
    "cancel_appointment": "cancelled an appointment",
    "rate_visit": "rated a visit",
    "assign_doctor": "assigned the patient to a doctor",
    # Not shown on the patient's activity page, but in the admin's log
    # viewer (FR-26, routers/admin.py):
    "view_record": "opened the record",
    "view_visits": "viewed the visit history",
    "view_activity": "viewed the activity history",
    "view_report": "opened a report",
    "view_appointments": "viewed the appointments",
    "search_patients": "searched for patients",
    "password_reset": "reset their password with an email code",
    "create_staff": "created a staff account",
    "edit_staff": "edited a staff account",
    "deactivate_staff": "deactivated a staff account",
    "activate_staff": "activated a staff account",
    "set_staff_password": "set a new password for a staff account",
    "set_doctor_hours": "changed a doctor's working hours",
    "add_doctor_leave": "added leave for a doctor",
    "remove_doctor_leave": "removed a doctor's leave",
    "move_appointment": "moved an appointment to another doctor",
    "archive_patient": "archived the whole record",
    "restore_patient": "restored the archived record",
    "set_account_password": "set a new password for the account",
    "upload_report": "uploaded a report",
    "archive_report": "removed a report",
    "caregiver_link_request": "asked for caregiver access",
    "caregiver_link_approved": "approved caregiver access",
    "caregiver_link_rejected": "rejected a caregiver request",
    "caregiver_link_removed": "removed caregiver access",
    "change_email": "changed the login email",
    "change_phone": "changed the login phone number",
    "set_account_email": "set a new login email for the account",
    "edit_caregiver": "edited a caregiver account",
    "deactivate_caregiver": "deactivated a caregiver account",
    "activate_caregiver": "activated a caregiver account",
}


def describe(action: str) -> str:
    if action.startswith("denied:"):
        return "was refused access to the record"
    return DESCRIPTIONS.get(action, action.replace("_", " "))


def describe_log(action: str) -> str:
    """For the admin's log viewer: like describe(), but a refused attempt
    also says what was tried, e.g. "was refused: opened the record"."""
    if action.startswith("denied:"):
        return "was refused: " + describe(action.removeprefix("denied:"))
    return describe(action)


def kind(action: str) -> str:
    """A coarse type, so the app can pick an icon and colour."""
    if action.startswith("denied:"):
        return "denied"
    if action.startswith(("view_", "search_")):
        return "view"
    # Before the prefix loop: "create_staff" is an admin action, not "create".
    if action.endswith(("_staff", "_caregiver", "_doctor_hours", "_doctor_leave")) or action in ("set_staff_password", "set_account_password"):
        return "admin"
    if action in ("register_walk_in", "book_appointment", "rate_visit"):
        return "create"
    if action == "cancel_appointment":
        return "archive"
    if action in ("set_account_email",):
        return "admin"
    if action in ("move_appointment", "restore_patient", "change_email", "change_phone"):
        return "edit"
    for prefix in ("add_", "edit_", "archive_", "upload_", "create_", "update_"):
        if action.startswith(prefix):
            return prefix.rstrip("_")
    if action.startswith("caregiver_link_") or action == "assign_doctor":
        return "access"
    return "other"


@router.get("/{patient_id}/activity", response_model=list[ActivityOut])
def get_activity(
    conn: DBSession,
    patient_id: int,
    request: Request,
    limit: int = Query(200, ge=1, le=1000),
    user: dict = Depends(get_current_user),
):
    open_patient_record(conn, user, patient_id, "view_activity", request)

    # Changes only: leave out views and refused attempts. The patterns are
    # passed as values, like any other value, not written into the SQL.
    rows = conn.execute(
        """
        SELECT l.id, l.action, l.details, l.created_at,
               u.full_name AS user_name, u.role AS user_role
        FROM access_logs l
        JOIN users u ON u.id = l.user_id
        WHERE l.patient_id = %(pid)s
          AND l.action NOT LIKE %(views)s
          AND l.action NOT LIKE %(denied)s
        ORDER BY l.id DESC
        LIMIT %(limit)s
        """,
        {"pid": patient_id, "views": "view_%", "denied": "denied:%", "limit": limit},
    ).fetchall()

    return [
        {
            **row,
            "description": describe(row["action"]),
            "kind": kind(row["action"]),
        }
        for row in rows
    ]
