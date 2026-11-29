"""Reception: walk-in patients and patient search (US-12, FR-09, FR-10).

    POST /patients                register a walk-in patient (no app account)
    GET  /patients?q=...          find patients by ID, name or phone
    PUT  /patients/{id}/details   correct a walk-in's details (the
                                  receptionist who registered them)

Receptionists see who a patient is (name, ID, age, contact), never their
medical record: NFR-03 limits records to the patient, their doctor, their
approved caregiver and admins. open_patient_record still refuses them.

Duplicate warning (FR-10): before registering, existing patients with the
same phone, the same email, or the same name and date of birth are looked
up. If any are found the patient is NOT saved; the reply is 409 with the
matches, and the receptionist either goes back or sends the request again
with confirm_duplicate=true. FR-10 names "same email and phone"; walk-ins
often have no email, so any one of these matches is enough to warn.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from fastapi.encoders import jsonable_encoder

from access import describe_changes, log_access
from db import DB, DBSession
from deps import require_roles
from schemas import PatientIn, PatientSummary, WalkInIn

router = APIRouter(prefix="/patients", tags=["Reception"])

SUMMARY_COLUMNS = """
    p.id, p.patient_code, p.full_name, p.date_of_birth,
    date_part('year', age(p.date_of_birth))::int AS age,
    p.gender, p.blood_group, p.phone, p.email, p.address,
    p.user_id IS NOT NULL AS has_account,
    p.registered_by, reg.full_name AS registered_by_name, p.created_at
"""


def load_summary(conn: DB, patient_id: int) -> dict | None:
    return conn.execute(
        "SELECT " + SUMMARY_COLUMNS + """, p.is_archived
        FROM patients p JOIN users reg ON reg.id = p.registered_by
        WHERE p.id = %s
        """,
        (patient_id,),
    ).fetchone()


def find_duplicates(conn: DB, data: WalkInIn) -> list[dict]:
    """Existing patients that look like the new one, with the reasons.

    Phones compare on their last 10 digits, so "03001234567" and
    "+923001234567" count as the same number."""
    # The inner query works out the three checks for each patient; the outer
    # one keeps only patients where at least one is true, so the database
    # does the filtering instead of sending every patient to Python.
    rows = conn.execute(
        "SELECT * FROM (SELECT " + SUMMARY_COLUMNS + """,
            (%(phone)s::text IS NOT NULL AND
             right(regexp_replace(p.phone, '[^0-9]', '', 'g'), 10)
               = right(regexp_replace(%(phone)s::text, '[^0-9]', '', 'g'), 10)
            ) AS same_phone,
            (%(email)s::text IS NOT NULL AND
             lower(p.email) = lower(%(email)s::text)
            ) AS same_email,
            (lower(p.full_name) = lower(%(name)s) AND p.date_of_birth = %(dob)s
            ) AS same_person
        FROM patients p
        JOIN users reg ON reg.id = p.registered_by
        WHERE NOT p.is_archived
        ) checked
        WHERE same_phone OR same_email OR same_person
        ORDER BY id
        LIMIT 10
        """,
        {"phone": data.phone, "email": data.email,
         "name": data.full_name, "dob": data.date_of_birth},
    ).fetchall()

    reasons = (
        ("same_phone", "same phone number"),
        ("same_email", "same email"),
        ("same_person", "same name and date of birth"),
    )
    return [
        {**row, "match_reasons": [text for flag, text in reasons if row[flag]]}
        for row in rows
    ]


@router.post("", response_model=PatientSummary, status_code=status.HTTP_201_CREATED)
def register_walk_in(
    conn: DBSession,
    data: WalkInIn,
    request: Request,
    user: dict = Depends(require_roles("receptionist", "admin")),
):
    """US-12, FR-09: the patient gets a PT-... ID like everyone else, but no
    login account (user_id stays NULL). registered_by records who did it."""
    matches = find_duplicates(conn, data)
    if matches and not data.confirm_duplicate:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            {
                "message": "This patient may already be registered",
                "matches": jsonable_encoder(
                    [PatientSummary(**m) for m in matches]
                ),
            },
        )

    new_id = conn.execute(
        """
        INSERT INTO patients (user_id, full_name, date_of_birth, gender,
                              blood_group, phone, email, address, registered_by)
        VALUES (NULL, %s, %s, %s, %s, %s, %s, %s, %s)
        RETURNING id
        """,
        (
            data.full_name, data.date_of_birth, data.gender, data.blood_group,
            data.phone, data.email, data.address, user["id"],
        ),
    ).fetchone()["id"]

    # If it was registered despite a warning, the history says so.
    details = None
    if matches:
        codes = ", ".join(m["patient_code"] for m in matches)
        details = f"registered despite possible duplicate of {codes}"
    log_access(conn, user["id"], new_id, "register_walk_in", request, details)

    return load_summary(conn, new_id)


@router.get("", response_model=list[PatientSummary])
def search_patients(
    conn: DBSession,
    request: Request,
    q: str = Query("", max_length=100),
    user: dict = Depends(require_roles("receptionist", "admin")),
):
    """Find a patient by ID (PT-000005), part of the name, or part of the
    phone number. Empty q: the 50 most recently registered."""
    q = q.strip()
    # Escape LIKE's special characters so "%" or "_" typed by the user are
    # searched for literally.
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    digits = "".join(ch for ch in q if ch.isdigit())

    rows = conn.execute(
        "SELECT " + SUMMARY_COLUMNS + """
        FROM patients p
        JOIN users reg ON reg.id = p.registered_by
        WHERE NOT p.is_archived
          AND (%(q)s = ''
               OR p.patient_code ILIKE %(like)s
               OR p.full_name ILIKE %(like)s
               OR (%(digits)s <> '' AND
                   regexp_replace(p.phone, '[^0-9]', '', 'g') LIKE %(digits_like)s))
        ORDER BY p.created_at DESC
        LIMIT 50
        """,
        {"q": q, "like": f"%{escaped}%", "digits": digits,
         "digits_like": f"%{digits}%"},
    ).fetchall()

    if q:
        log_access(conn, user["id"], None, "search_patients", request, q)
    return rows


@router.put("/{patient_id}/details", response_model=PatientSummary)
def update_walk_in_details(
    conn: DBSession,
    patient_id: int,
    data: PatientIn,
    request: Request,
    user: dict = Depends(require_roles("receptionist")),
):
    """Fix a typo in a walk-in's name, phone, etc. Allowed only for a walk-in
    (no app account: patients with the app keep their own details) that
    this receptionist registered. Medical data is never touched here."""
    old = load_summary(conn, patient_id)
    # FR-27: an archived record cannot be changed, and non-admins do not see
    # it at all (same answer as open_patient_record gives).
    if old is not None and old["is_archived"]:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Patient not found")
    allowed = (
        old is not None
        and not old["has_account"]
        and old["registered_by"] == user["id"]
    )
    if not allowed:
        log_access(conn, user["id"], patient_id if old else None,
                   "denied:update_profile", request)
        conn.commit()  # keep the log row; get_db rolls back on raise
        raise HTTPException(
            status.HTTP_403_FORBIDDEN,
            "You can only edit walk-in patients you registered",
        )

    conn.execute(
        """
        UPDATE patients
        SET full_name = %s, date_of_birth = %s, gender = %s, blood_group = %s,
            phone = %s, email = %s, address = %s,
            updated_at = now(), updated_by = %s
        WHERE id = %s
        """,
        (
            data.full_name, data.date_of_birth, data.gender, data.blood_group,
            data.phone, data.email, data.address, user["id"], patient_id,
        ),
    )
    # Same action as a profile edit, so the activity history shows it.
    log_access(conn, user["id"], patient_id, "update_profile", request,
               describe_changes(old, data.model_dump()) or "no changes")
    return load_summary(conn, patient_id)
