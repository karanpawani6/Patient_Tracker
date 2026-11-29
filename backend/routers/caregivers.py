"""Caregiver links, E1 (FR-04, US-07, US-10).

A caregiver asks to manage a patient; the patient approves, rejects or
later removes that access. Once a link is approved, the caregiver passes
the access check in access.py (NFR-03) and can open and update the
patient's record (FR-08). Removing it takes the access away at once,
because the check reads the link status on every request.

    POST  /caregiver-links          caregiver sends a request (patient code)
    GET   /caregiver-links          the links that involve me
    PATCH /caregiver-links/{id}     change status: approve, reject, remove

Status changes:

    pending  --patient approves-->  approved  --patient or caregiver-->  removed
    pending  --patient rejects--->  rejected
    pending  --caregiver cancels->  removed
"""

from fastapi import APIRouter, Depends, HTTPException, Request, status
from psycopg import errors

from access import log_access
from db import DB, DBSession
from deps import get_current_user, require_roles
from schemas import CaregiverLinkOut, CaregiverLinkRequest, CaregiverLinkUpdate

router = APIRouter(prefix="/caregiver-links", tags=["Caregiver links"])

# Who may move a link from which status to which. Anything not listed
# here is refused, so this table is the whole rule set.
ALLOWED_CHANGES = {
    "patient": {
        "pending": {"approved", "rejected"},
        "approved": {"removed"},
    },
    "caregiver": {
        "pending": {"removed"},  # cancel my request
        "approved": {"removed"},  # stop managing this patient
    },
}

LINK_SELECT = """
    SELECT l.id, l.status, l.relationship, l.requested_at, l.responded_at,
           l.patient_id, p.patient_code, p.full_name AS patient_name,
           p.user_id AS patient_user_id,
           l.caregiver_id, u.full_name AS caregiver_name,
           u.email AS caregiver_email, u.phone AS caregiver_phone
    FROM caregiver_links l
    JOIN patients p ON p.id = l.patient_id
    JOIN users u ON u.id = l.caregiver_id
"""


def for_viewer(link: dict, user: dict) -> dict:
    """A caregiver sees the patient's name only after approval, so typing
    random patient codes cannot reveal who the patients are."""
    if user["role"] == "caregiver" and link["status"] != "approved":
        link = {**link, "patient_name": None}
    return link


def load_link(conn: DB, link_id: int) -> dict | None:
    return conn.execute(LINK_SELECT + " WHERE l.id = %s", (link_id,)).fetchone()


@router.post("", response_model=CaregiverLinkOut, status_code=status.HTTP_201_CREATED)
def request_link(
    conn: DBSession,
    data: CaregiverLinkRequest,
    request: Request,
    user: dict = Depends(require_roles("caregiver")),
):
    """US-10: the caregiver enters the patient ID the patient gave them."""
    patient = conn.execute(
        "SELECT id, user_id FROM patients WHERE patient_code = %s AND NOT is_archived",
        (data.patient_code,),
    ).fetchone()
    if patient is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "No patient found with this ID")
    if patient["user_id"] is None:
        # A walk-in registered by reception has no account to approve with.
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST,
            "This patient does not use the app, so they cannot approve requests",
        )

    try:
        link_id = conn.execute(
            """
            INSERT INTO caregiver_links (caregiver_id, patient_id, relationship)
            VALUES (%s, %s, %s)
            RETURNING id
            """,
            (user["id"], patient["id"], data.relationship),
        ).fetchone()["id"]
    except errors.UniqueViolation:
        # caregiver_links_active_unique: one pending/approved link per pair.
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "You already have a pending or approved link with this patient",
        )

    # The requester is the log row's user, so only the relationship is new.
    log_access(conn, user["id"], patient["id"], "caregiver_link_request", request,
               f"as {data.relationship}" if data.relationship else None)
    return for_viewer(load_link(conn, link_id), user)


@router.get("", response_model=list[CaregiverLinkOut])
def list_my_links(
    conn: DBSession,
    user: dict = Depends(require_roles("patient", "caregiver")),
):
    """Patient: requests waiting for an answer and caregivers with access.
    Caregiver: the latest link to each patient, whatever its status, so
    they can see whether a request was approved or rejected."""
    if user["role"] == "patient":
        links = conn.execute(
            LINK_SELECT
            + " WHERE p.user_id = %s AND l.status IN ('pending', 'approved')"
            " ORDER BY l.status DESC, l.requested_at DESC",  # pending first
            (user["id"],),
        ).fetchall()
    else:
        # DISTINCT ON (patient_id) keeps the first row per patient in the
        # inner ORDER BY, i.e. the newest link; the outer query sorts them.
        links = conn.execute(
            "SELECT * FROM ("
            "  SELECT DISTINCT ON (patient_id) * FROM ("
            + LINK_SELECT
            + "    WHERE l.caregiver_id = %s AND NOT p.is_archived"
            "  ) all_links"
            "  ORDER BY patient_id, requested_at DESC"
            ") latest"
            " ORDER BY requested_at DESC",
            (user["id"],),
        ).fetchall()
    return [for_viewer(l, user) for l in links]


@router.patch("/{link_id}", response_model=CaregiverLinkOut)
def change_link_status(
    conn: DBSession,
    link_id: int,
    data: CaregiverLinkUpdate,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """US-07: the patient approves, rejects or removes; the caregiver can
    cancel a request or stop managing the patient."""
    link = load_link(conn, link_id)
    is_party = link is not None and (
        (user["role"] == "patient" and link["patient_user_id"] == user["id"])
        or (user["role"] == "caregiver" and link["caregiver_id"] == user["id"])
    )
    if not is_party:
        # Same answer whether the link does not exist or is someone else's.
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Link not found")

    allowed = ALLOWED_CHANGES[user["role"]].get(link["status"], set())
    if data.status not in allowed:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            f"This link is already {link['status']} and cannot be changed to {data.status}",
        )

    # "AND status = old status": if the other person changed it a moment
    # ago (e.g. cancelled while the patient was approving), nothing is updated.
    updated = conn.execute(
        """
        UPDATE caregiver_links SET status = %s, responded_at = now()
        WHERE id = %s AND status = %s
        RETURNING id
        """,
        (data.status, link_id, link["status"]),
    ).fetchone()
    if updated is None:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "This link was changed meanwhile. Please reload."
        )

    who = link["caregiver_name"] + (
        f" ({link['relationship']})" if link["relationship"] else ""
    )
    log_access(conn, user["id"], link["patient_id"], f"caregiver_link_{data.status}",
               request, who)
    return for_viewer(load_link(conn, link_id), user)
