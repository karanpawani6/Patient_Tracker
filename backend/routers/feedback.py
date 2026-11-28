"""Visit ratings, E4 (FR-21, FR-22).

    POST /visits/{id}/feedback     the patient rates a visit, 1 to 5 stars (FR-21)
    GET  /admin/feedback           every rating and each doctor's average (FR-22)

A visit row only exists once the checkup has happened (the doctor writes
it afterwards), so every visit counts as "completed". A correction is not
a new checkup, so only original visits (corrects_visit_id IS NULL) can be
rated.

"Once per visit" is enforced by the database: feedback.visit_id is UNIQUE
(001_schema.sql). A second rating raises UniqueViolation, which becomes a
409, even if two arrive at the same moment.

Who sees ratings: the patient (on their visit history), caregivers and
admins. Doctors do not (see list_visits in visits.py), so patients can rate
honestly.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from psycopg import errors

from access import log_access, open_patient_record
from db import DBSession
from deps import require_roles
from schemas import FeedbackIn, FeedbackOverview, VisitFeedback

router = APIRouter(tags=["Feedback"])


@router.post(
    "/visits/{visit_id}/feedback",
    response_model=VisitFeedback,
    status_code=status.HTTP_201_CREATED,
)
def rate_visit(
    conn: DBSession,
    visit_id: int,
    data: FeedbackIn,
    request: Request,
    user: dict = Depends(require_roles("patient")),
):
    """FR-21, US-08."""
    visit = conn.execute(
        """
        SELECT v.id, v.patient_id, v.visit_date, v.corrects_visit_id,
               u.full_name AS doctor_name
        FROM visits v JOIN users u ON u.id = v.doctor_id
        WHERE v.id = %s
        """,
        (visit_id,),
    ).fetchone()
    if visit is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Visit not found")
    # A patient may only rate their own visits (NFR-03).
    open_patient_record(conn, user, visit["patient_id"], "rate_visit", request, log=False)

    if visit["corrects_visit_id"] is not None:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "This entry is a correction. Rate the original visit instead.",
        )

    try:
        row = conn.execute(
            """
            INSERT INTO feedback (visit_id, patient_id, rating, comment)
            VALUES (%s, %s, %s, %s)
            RETURNING rating, comment, created_at
            """,
            (visit_id, visit["patient_id"], data.rating, data.comment or None),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(status.HTTP_409_CONFLICT, "You have already rated this visit")

    # The activity history (which the doctor can read) says that a visit
    # was rated, but not the stars or the comment.
    log_access(conn, user["id"], visit["patient_id"], "rate_visit", request,
               f"visit on {visit['visit_date']:%d %b %Y} with Dr. {visit['doctor_name']}")
    return row


@router.get("/admin/feedback", response_model=FeedbackOverview)
def feedback_overview(
    conn: DBSession,
    doctor_id: int | None = Query(None, description="Only this doctor's ratings"),
    limit: int = Query(200, ge=1, le=1000),
    user: dict = Depends(require_roles("admin")),
):
    """FR-22, US-22: the average rating of every doctor (also those with no
    ratings yet), and the ratings themselves, newest first."""
    doctors = conn.execute(
        """
        SELECT d.user_id AS doctor_id, u.full_name AS doctor_name,
               d.specialization, u.is_active,
               count(f.id) AS ratings,
               round(avg(f.rating), 2)::float AS average
        FROM doctors d
        JOIN users u ON u.id = d.user_id
        LEFT JOIN visits v ON v.doctor_id = d.user_id
        LEFT JOIN feedback f ON f.visit_id = v.id
        GROUP BY d.user_id, u.full_name, d.specialization, u.is_active
        ORDER BY u.full_name
        """
    ).fetchall()

    feedback = conn.execute(
        """
        SELECT f.id, f.rating, f.comment, f.created_at,
               v.id AS visit_id, v.visit_date,
               v.doctor_id, du.full_name AS doctor_name,
               p.id AS patient_id, p.patient_code, p.full_name AS patient_name
        FROM feedback f
        JOIN visits v ON v.id = f.visit_id
        JOIN users du ON du.id = v.doctor_id
        JOIN patients p ON p.id = f.patient_id
        WHERE %(doctor)s::bigint IS NULL OR v.doctor_id = %(doctor)s
        ORDER BY f.created_at DESC
        LIMIT %(limit)s
        """,
        {"doctor": doctor_id, "limit": limit},
    ).fetchall()

    return {"doctors": doctors, "feedback": feedback}
