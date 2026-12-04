"""Patient records, E2 (FR-05, FR-06, FR-08, FR-09, FR-25, FR-27).

Profile:
    POST /patients/me              a patient creates their own profile
    GET  /patients/me              the logged-in patient's full record
    GET  /patients/{id}            a full record (access checked)
    PUT  /patients/{id}            update profile fields

Entries (conditions, allergies, medications), for each section:
    POST   /patients/{id}/{section}            add
    PUT    /patients/{id}/{section}/{entry}    edit
    DELETE /patients/{id}/{section}/{entry}    archive (never a real delete)

Doctors (one the patient has booked) may add and edit entries but not edit the
personal details or archive entries (refuse_doctor in access.py).
"""

from fastapi import APIRouter, Depends, HTTPException, Request, status
from psycopg import errors, sql
from pydantic import BaseModel

from access import describe_changes, log_access, open_patient_record, refuse_doctor
from db import DB, DBSession
from deps import get_current_user, require_roles
from routers.reports import load_reports
from schemas import (
    AllergyIn,
    AllergyOut,
    ConditionIn,
    ConditionOut,
    MedicationIn,
    MedicationOut,
    PatientIn,
    PatientOut,
    PatientRecord,
)

router = APIRouter(prefix="/patients", tags=["Patients"])

# Each section: URL name -> (table name, input model, output model).
# Table and column names come from this file, never from the request, so
# building SQL with sql.Identifier is safe; values still go through %s.
SECTIONS: dict[str, tuple[str, type[BaseModel], type[BaseModel]]] = {
    "conditions": ("medical_conditions", ConditionIn, ConditionOut),
    "allergies": ("allergies", AllergyIn, AllergyOut),
    "medications": ("medications", MedicationIn, MedicationOut),
}

PROFILE_SELECT = """
    SELECT p.*, date_part('year', age(p.date_of_birth))::int AS age,
           (SELECT email FROM users WHERE id = p.user_id) AS account_email,
           reg.full_name AS registered_by_name,
           upd.full_name AS updated_by_name
    FROM patients p
    JOIN users reg ON reg.id = p.registered_by
    LEFT JOIN users upd ON upd.id = p.updated_by
    WHERE p.id = %s
"""


# ---------------- helpers ----------------

def load_entries(conn: DB, table: str, patient_id: int) -> list[dict]:
    """Active (not archived) entries, newest first, with who entered them."""
    query = sql.SQL(
        """
        SELECT e.*, u.full_name AS entered_by_name,
               upd.full_name AS updated_by_name
        FROM {table} e
        JOIN users u ON u.id = e.entered_by
        LEFT JOIN users upd ON upd.id = e.updated_by
        WHERE e.patient_id = %s AND NOT e.is_archived
        ORDER BY e.created_at DESC
        """
    ).format(table=sql.Identifier(table))
    return conn.execute(query, (patient_id,)).fetchall()


def load_entry(conn: DB, table: str, patient_id: int, entry_id: int) -> dict:
    query = sql.SQL(
        """
        SELECT e.*, u.full_name AS entered_by_name,
               upd.full_name AS updated_by_name
        FROM {table} e
        JOIN users u ON u.id = e.entered_by
        LEFT JOIN users upd ON upd.id = e.updated_by
        WHERE e.id = %s AND e.patient_id = %s AND NOT e.is_archived
        """
    ).format(table=sql.Identifier(table))
    entry = conn.execute(query, (entry_id, patient_id)).fetchone()
    if entry is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Entry not found")
    return entry


def build_record(conn: DB, patient_id: int) -> dict:
    return {
        "profile": conn.execute(PROFILE_SELECT, (patient_id,)).fetchone(),
        "conditions": load_entries(conn, "medical_conditions", patient_id),
        "allergies": load_entries(conn, "allergies", patient_id),
        "medications": load_entries(conn, "medications", patient_id),
        "reports": load_reports(conn, patient_id),
    }


def own_patient_id(conn: DB, user: dict) -> int:
    row = conn.execute(
        "SELECT id FROM patients WHERE user_id = %s", (user["id"],)
    ).fetchone()
    if row is None:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND, "You have not created your patient profile yet"
        )
    return row["id"]


# ---------------- profile ----------------

@router.post("/me", response_model=PatientOut, status_code=status.HTTP_201_CREATED)
def create_my_profile(
    conn: DBSession,
    data: PatientIn,
    request: Request,
    user: dict = Depends(require_roles("patient")),
):
    """FR-05, FR-09: the patient fills in their details once. The database
    gives them a patient code like PT-000001. An account with a login email
    uses it as the profile's email (one email per patient)."""
    try:
        row = conn.execute(
            """
            INSERT INTO patients (user_id, full_name, date_of_birth, gender,
                                  blood_group, phone, email, address, registered_by)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id
            """,
            (
                user["id"], data.full_name, data.date_of_birth, data.gender,
                data.blood_group, data.phone, user["email"] or data.email,
                data.address, user["id"],
            ),
        ).fetchone()
    except errors.UniqueViolation:
        raise HTTPException(status.HTTP_409_CONFLICT, "Your profile already exists")

    log_access(conn, user["id"], row["id"], "create_profile", request)
    return conn.execute(PROFILE_SELECT, (row["id"],)).fetchone()


@router.get("/me", response_model=PatientRecord)
def get_my_record(
    conn: DBSession,
    request: Request,
    user: dict = Depends(require_roles("patient")),
):
    patient_id = own_patient_id(conn, user)
    open_patient_record(conn, user, patient_id, "view_record", request)
    return build_record(conn, patient_id)


@router.get("/{patient_id}", response_model=PatientRecord)
def get_record(
    conn: DBSession,
    patient_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    open_patient_record(conn, user, patient_id, "view_record", request)
    return build_record(conn, patient_id)


@router.put("/{patient_id}", response_model=PatientOut)
def update_profile(
    conn: DBSession,
    patient_id: int,
    data: PatientIn,
    request: Request,
    user: dict = Depends(get_current_user),
):
    old = open_patient_record(conn, user, patient_id, "update_profile", request, log=False)
    refuse_doctor(conn, user, patient_id, "update_profile", request,
                  "Doctors cannot change a patient's personal details")
    # A patient with a login email keeps it as the profile's email: it is
    # changed only by the owner with a code (/auth/me/change-email) or by
    # an admin, never from this form.
    new = data.model_dump()
    login = conn.execute(
        "SELECT u.email FROM patients p JOIN users u ON u.id = p.user_id WHERE p.id = %s",
        (patient_id,),
    ).fetchone()
    if login and login["email"]:
        new["email"] = login["email"]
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
            data.phone, new["email"], data.address, user["id"], patient_id,
        ),
    )
    # Activity history: who changed which fields, from what to what.
    log_access(conn, user["id"], patient_id, "update_profile", request,
               describe_changes(old, new) or "no changes")
    return conn.execute(PROFILE_SELECT, (patient_id,)).fetchone()


# ---------------- conditions, allergies, medications ----------------

def add_section_routes(section: str, table: str, In: type[BaseModel], Out: type[BaseModel]):
    """Registers add / edit / archive endpoints for one section.

    The three sections work the same way and differ only in their table
    and fields, so one function builds the endpoints for all three.
    """
    table_id = sql.Identifier(table)

    @router.post(
        f"/{{patient_id}}/{section}",
        response_model=Out,
        status_code=status.HTTP_201_CREATED,
        name=f"add_{section}",
    )
    def add_entry(
        conn: DBSession,
        patient_id: int,
        data: In,  # type: ignore[valid-type]
        request: Request,
        user: dict = Depends(get_current_user),
    ):
        open_patient_record(conn, user, patient_id, f"add_{section}", request, log=False)
        values = data.model_dump()
        query = sql.SQL(
            "INSERT INTO {table} (patient_id, entered_by, {cols}) "
            "VALUES (%s, %s, {params}) RETURNING id"
        ).format(
            table=table_id,
            cols=sql.SQL(", ").join(map(sql.Identifier, values)),
            params=sql.SQL(", ").join(sql.Placeholder() * len(values)),
        )
        new_id = conn.execute(
            query, (patient_id, user["id"], *values.values())
        ).fetchone()["id"]
        # The first field is the entry's name: condition, allergen, medicine.
        log_access(conn, user["id"], patient_id, f"add_{section}", request,
                   str(next(iter(values.values()))))
        return load_entry(conn, table, patient_id, new_id)

    @router.put(
        f"/{{patient_id}}/{section}/{{entry_id}}",
        response_model=Out,
        name=f"edit_{section}",
    )
    def edit_entry(
        conn: DBSession,
        patient_id: int,
        entry_id: int,
        data: In,  # type: ignore[valid-type]
        request: Request,
        user: dict = Depends(get_current_user),
    ):
        open_patient_record(conn, user, patient_id, f"edit_{section}", request, log=False)
        old = load_entry(conn, table, patient_id, entry_id)  # 404 if missing
        values = data.model_dump()
        query = sql.SQL(
            "UPDATE {table} SET {assignments}, updated_at = now(), updated_by = %s "
            "WHERE id = %s AND patient_id = %s"
        ).format(
            table=table_id,
            assignments=sql.SQL(", ").join(
                sql.SQL("{} = %s").format(sql.Identifier(col)) for col in values
            ),
        )
        conn.execute(query, (*values.values(), user["id"], entry_id, patient_id))
        name = old[next(iter(values))]
        changes = describe_changes(old, values) or "no changes"
        log_access(conn, user["id"], patient_id, f"edit_{section}", request,
                   f"{name}: {changes}")
        return load_entry(conn, table, patient_id, entry_id)

    @router.delete(
        f"/{{patient_id}}/{section}/{{entry_id}}",
        status_code=status.HTTP_204_NO_CONTENT,
        name=f"archive_{section}",
    )
    def archive_entry(
        conn: DBSession,
        patient_id: int,
        entry_id: int,
        request: Request,
        user: dict = Depends(get_current_user),
    ):
        """FR-27: the row stays in the database, marked archived."""
        open_patient_record(conn, user, patient_id, f"archive_{section}", request, log=False)
        refuse_doctor(conn, user, patient_id, f"archive_{section}", request,
                      "Doctors can add and edit entries but not remove them")
        entry = load_entry(conn, table, patient_id, entry_id)  # 404 if missing
        conn.execute(
            sql.SQL(
                "UPDATE {table} SET is_archived = TRUE, updated_at = now(), updated_by = %s "
                "WHERE id = %s"
            ).format(table=table_id),
            (user["id"], entry_id),
        )
        first_field = next(iter(In.model_fields))
        log_access(conn, user["id"], patient_id, f"archive_{section}", request,
                   str(entry[first_field]))


for _section, (_table, _in, _out) in SECTIONS.items():
    add_section_routes(_section, _table, _in, _out)
