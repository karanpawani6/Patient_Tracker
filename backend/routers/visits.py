"""Doctor features and visit history, E3 (FR-12 to FR-17).

    GET  /doctor/patients?q=...    patients who booked this doctor (FR-12)
    GET  /patients/{id}/visits     visit history, newest first (FR-13, FR-17)
    POST /patients/{id}/visits     a doctor adds a visit (FR-14, FR-15, FR-16)
    GET  /patients/{id}/visits/open-appointment
                                   the booking today a new visit would complete

One booked appointment gets exactly one visit. A new visit (not a
correction) needs a booked appointment of this patient with this doctor
today; saving the visit marks it completed, so a second visit is refused.
To change a visit the doctor edits it, which the app shows as "Edit visit".

Visits, prescriptions and visit_conditions are append-only: database
triggers reject UPDATE and DELETE (FR-15). An edit is stored as a new visit with
corrects_visit_id pointing at the version it replaces; the app shows the
latest version and keeps the earlier ones viewable. Only the latest version
can be edited, and only by the doctor who wrote the visit.

A visit, its prescriptions and its linked conditions are saved in one
transaction (get_db commits only if the whole request succeeds), so a
dropped connection never leaves half a visit behind (NFR-14).

Who can see visits: whoever may open the record (patient, a doctor the
patient has booked, approved caregiver, admin; NFR-03). Only a doctor the
patient has booked adds them;
patients and caregivers can only read them (FR-17).
"""

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from fastapi.encoders import jsonable_encoder

from access import log_access, open_patient_record
from db import DB, DBSession
from deps import require_roles, get_current_user
from routers.reception import SUMMARY_COLUMNS
from schemas import AllergyWarning, OpenAppointmentOut, PatientSummary, VisitIn, VisitOut

router = APIRouter(tags=["Visits"])

# One query loads a visit with everything that belongs to it. The
# sub-queries build the prescription and condition lists as JSON, which
# psycopg turns into Python lists, so there is one query per request
# instead of one per visit.
VISIT_SELECT = """
    SELECT v.id, v.patient_id, v.visit_date, v.doctor_id,
           u.full_name AS doctor_name, d.specialization AS doctor_specialization,
           v.diagnosis, v.notes, v.corrects_visit_id,
           COALESCE((
               SELECT json_agg(json_build_object(
                          'id', p.id, 'medicine_name', p.medicine_name,
                          'dosage', p.dosage, 'frequency', p.frequency,
                          'duration_days', p.duration_days,
                          'instructions', p.instructions) ORDER BY p.id)
               FROM prescriptions p WHERE p.visit_id = v.id
           ), '[]') AS prescriptions,
           COALESCE((
               SELECT json_agg(json_build_object(
                          'id', c.id, 'condition_name', c.condition_name)
                          ORDER BY c.condition_name)
               FROM visit_conditions vc
               JOIN medical_conditions c ON c.id = vc.condition_id
               WHERE vc.visit_id = v.id
           ), '[]') AS conditions,
           ARRAY(
               SELECT later.id FROM visits later
               WHERE later.corrects_visit_id = v.id ORDER BY later.id
           ) AS corrected_by_visit_ids,
           (
               SELECT json_build_object('rating', f.rating, 'comment', f.comment,
                                        'created_at', f.created_at)
               FROM feedback f WHERE f.visit_id = v.id
           ) AS feedback
    FROM visits v
    JOIN users u ON u.id = v.doctor_id
    JOIN doctors d ON d.user_id = v.doctor_id
"""


# ---------------- helpers ----------------

def _normalise(text: str) -> str:
    return " ".join(text.lower().split())


def allergy_warnings(conn: DB, patient_id: int, data: VisitIn) -> list[dict]:
    """FR-16: prescribed medicines whose name matches a recorded allergy.

    A match is the allergen's name inside the medicine's name or the other
    way round, ignoring capitals: allergy "Penicillin" matches
    "Penicillin V 250 mg". It cannot know that amoxicillin is also a
    penicillin; that would need a drug database. The doctor still sees all
    allergies at the top of the visit form."""
    allergies = conn.execute(
        """
        SELECT allergen, severity, reaction FROM allergies
        WHERE patient_id = %s AND NOT is_archived
        """,
        (patient_id,),
    ).fetchall()

    warnings = []
    for p in data.prescriptions:
        medicine = _normalise(p.medicine_name)
        for a in allergies:
            allergen = _normalise(a["allergen"])
            if len(allergen) >= 3 and (allergen in medicine or medicine in allergen):
                warnings.append({"medicine_name": p.medicine_name, **a})
    return warnings


def todays_booking(conn: DB, patient_id: int, doctor_id: int, lock: bool = False) -> dict | None:
    """The booked (not yet completed) appointment of this patient with this
    doctor today, the one nearest to now. A new visit completes it. With
    lock=True the row stays locked until the request commits, so two
    "Save" presses at once cannot both use the same booking."""
    return conn.execute(
        """
        SELECT id, start_time FROM appointments
        WHERE patient_id = %s AND doctor_id = %s AND status = 'booked'
          AND (start_time AT TIME ZONE 'Asia/Karachi')::date
              = (now() AT TIME ZONE 'Asia/Karachi')::date
        ORDER BY abs(extract(epoch FROM start_time - now()))
        LIMIT 1
        """ + (" FOR UPDATE" if lock else ""),
        (patient_id, doctor_id),
    ).fetchone()


def load_visit(conn: DB, visit_id: int) -> dict:
    return conn.execute(VISIT_SELECT + " WHERE v.id = %s", (visit_id,)).fetchone()


# ---------------- endpoints ----------------

@router.get("/doctor/patients", response_model=list[PatientSummary])
def search_my_patients(
    conn: DBSession,
    request: Request,
    q: str = Query("", max_length=100),
    user: dict = Depends(require_roles("doctor")),
):
    """FR-12, US-14: only patients who have booked this doctor (a
    non-cancelled appointment, Step 8D). Empty q lists all of them, by name."""
    q = q.strip()
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    digits = "".join(ch for ch in q if ch.isdigit())
    rows = conn.execute(
        "SELECT " + SUMMARY_COLUMNS + """
        FROM patients p
        JOIN users reg ON reg.id = p.registered_by
        WHERE EXISTS (SELECT 1 FROM appointments a
                      WHERE a.patient_id = p.id AND a.doctor_id = %(doctor)s
                        AND a.status <> 'cancelled')
          AND NOT p.is_archived
          AND (%(q)s = ''
               OR p.patient_code ILIKE %(like)s
               OR p.full_name ILIKE %(like)s
               OR (%(digits)s <> '' AND
                   regexp_replace(p.phone, '[^0-9]', '', 'g') LIKE %(digits_like)s))
        ORDER BY p.full_name
        LIMIT 100
        """,
        {"doctor": user["id"], "q": q, "like": f"%{escaped}%",
         "digits": digits, "digits_like": f"%{digits}%"},
    ).fetchall()
    if q:
        log_access(conn, user["id"], None, "search_patients", request, q)
    return rows


@router.get("/patients/{patient_id}/visits", response_model=list[VisitOut])
def list_visits(
    conn: DBSession,
    patient_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """FR-13: every visit, however old, newest first. FR-17: patients and
    caregivers get the same list, and no endpoint lets them change it."""
    open_patient_record(conn, user, patient_id, "view_visits", request)
    visits = conn.execute(
        VISIT_SELECT + " WHERE v.patient_id = %s ORDER BY v.visit_date DESC, v.id DESC",
        (patient_id,),
    ).fetchall()
    # FR-21: doctors do not see how their patients rated them; admins do
    # (FR-22, /admin/feedback).
    if user["role"] == "doctor":
        for v in visits:
            v["feedback"] = None
    return visits


@router.get(
    "/patients/{patient_id}/visits/open-appointment", response_model=OpenAppointmentOut
)
def open_appointment(
    conn: DBSession,
    patient_id: int,
    request: Request,
    user: dict = Depends(require_roles("doctor")),
):
    """Whether the doctor may add a new visit now: the app shows "Add visit"
    only when there is a booked appointment today that has no visit yet."""
    open_patient_record(conn, user, patient_id, "view_visits", request, log=False)
    booking = todays_booking(conn, patient_id, user["id"])
    return {"appointment_id": booking["id"] if booking else None,
            "start_time": booking["start_time"] if booking else None}


@router.post(
    "/patients/{patient_id}/visits",
    response_model=VisitOut,
    status_code=status.HTTP_201_CREATED,
)
def add_visit(
    conn: DBSession,
    patient_id: int,
    data: VisitIn,
    request: Request,
    user: dict = Depends(require_roles("doctor")),
):
    """FR-14: the date (now) and the doctor (the caller) are recorded by
    the server, not sent by the app. open_patient_record makes sure the
    patient has booked this doctor (access.has_booked)."""
    open_patient_record(conn, user, patient_id, "add_visit", request, log=False)

    if conn.execute("SELECT 1 FROM doctors WHERE user_id = %s", (user["id"],)).fetchone() is None:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "Your doctor profile is incomplete. Ask an admin to finish it.",
        )

    # FR-15: an edit (correction) must point at a visit of the same
    # patient. The row is locked so two edits at once cannot both pass the
    # "latest version" check below.
    corrected = None
    if data.corrects_visit_id is not None:
        corrected = conn.execute(
            """
            SELECT id, visit_date, doctor_id FROM visits
            WHERE id = %s AND patient_id = %s
            FOR UPDATE
            """,
            (data.corrects_visit_id, patient_id),
        ).fetchone()
        if corrected is None:
            raise HTTPException(
                status.HTTP_422_UNPROCESSABLE_CONTENT,
                "The visit to correct was not found for this patient",
            )
        if corrected["doctor_id"] != user["id"]:
            raise HTTPException(
                status.HTTP_403_FORBIDDEN,
                "Only the doctor who wrote this visit can edit it",
            )
        if conn.execute(
            "SELECT 1 FROM visits WHERE corrects_visit_id = %s", (corrected["id"],)
        ).fetchone():
            raise HTTPException(
                status.HTTP_409_CONFLICT,
                "This visit was already edited. Reload and edit the latest version",
            )

    # Linked conditions must be this patient's own, current conditions.
    condition_ids = set(data.condition_ids)
    if condition_ids:
        found = {
            row["id"] for row in conn.execute(
                """
                SELECT id FROM medical_conditions
                WHERE patient_id = %s AND NOT is_archived AND id = ANY(%s)
                """,
                (patient_id, list(condition_ids)),
            ).fetchall()
        }
        if found != condition_ids:
            raise HTTPException(
                status.HTTP_422_UNPROCESSABLE_CONTENT,
                "Some linked conditions do not belong to this patient",
            )

    # FR-16: stop and warn, unless the doctor already saw the warning.
    warnings = allergy_warnings(conn, patient_id, data)
    if warnings and not data.acknowledge_allergy_warning:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            {
                "message": "A prescribed medicine matches a recorded allergy",
                "warnings": jsonable_encoder([AllergyWarning(**w) for w in warnings]),
            },
        )

    # The checkup this visit belongs to: today's booked appointment of this
    # patient with this doctor. It is marked completed below, so it can
    # never get a second visit. No booking today, no new visit. (An edit
    # has no appointment of its own; the original visit keeps it.)
    appointment = None
    if corrected is None:
        appointment = todays_booking(conn, patient_id, user["id"], lock=True)
        if appointment is None:
            raise HTTPException(
                status.HTTP_409_CONFLICT,
                "There is no booked appointment today to add a visit for",
            )

    visit_id = conn.execute(
        """
        INSERT INTO visits (patient_id, doctor_id, appointment_id, diagnosis, notes,
                            corrects_visit_id)
        VALUES (%s, %s, %s, %s, %s, %s)
        RETURNING id
        """,
        (patient_id, user["id"], appointment["id"] if appointment else None,
         data.diagnosis, data.notes, data.corrects_visit_id),
    ).fetchone()["id"]
    if appointment:
        conn.execute(
            "UPDATE appointments SET status = 'completed' WHERE id = %s",
            (appointment["id"],),
        )

    with conn.cursor() as cur:
        cur.executemany(
            """
            INSERT INTO prescriptions (visit_id, medicine_name, dosage, frequency,
                                       duration_days, instructions)
            VALUES (%s, %s, %s, %s, %s, %s)
            """,
            [
                (visit_id, p.medicine_name, p.dosage, p.frequency,
                 p.duration_days, p.instructions)
                for p in data.prescriptions
            ],
        )
        cur.executemany(
            "INSERT INTO visit_conditions (visit_id, condition_id) VALUES (%s, %s)",
            [(visit_id, cid) for cid in sorted(condition_ids)],
        )

    # Activity history: the diagnosis, and whether this was a correction or
    # went ahead despite an allergy warning.
    details = data.diagnosis[:150]
    if corrected:
        details += f" (correction of the visit on {corrected['visit_date']:%d %b %Y})"
    if warnings:
        pairs = ", ".join(f"{w['medicine_name']} / {w['allergen']}" for w in warnings)
        details += f" (allergy warning overridden: {pairs})"
    log_access(conn, user["id"], patient_id, "add_visit", request, details)

    return load_visit(conn, visit_id)
