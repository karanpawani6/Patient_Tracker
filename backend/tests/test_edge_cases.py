"""Edge cases: repeated submits at the same moment, long input, archived records."""

from concurrent.futures import ThreadPoolExecutor

from conftest import PASSWORD, PROFILE, unique_email
from test_care import book, book_now, slot


def test_double_submit_register_only_one_account(client, db):
    email = unique_email("double")
    body = {"full_name": "Double Click", "email": email, "password": PASSWORD, "role": "patient"}
    with ThreadPoolExecutor(4) as pool:
        codes = sorted(pool.map(lambda _: client.post("/auth/register", json=body).status_code, range(4)))
    assert codes == [201, 409, 409, 409]
    assert db.execute("SELECT count(*) c FROM users WHERE lower(email)=%s", (email,)).fetchone()["c"] == 1


def test_double_submit_booking_only_one_appointment(patient_with_profile, make_user, db):
    doc = make_user("doctor")
    patients = [patient_with_profile(full_name=f"Racer {i}") for i in range(4)]
    when = slot(7, 11)
    with ThreadPoolExecutor(4) as pool:
        codes = sorted(pool.map(lambda p: book(p, p.pid, doc.id, when).status_code, patients))
    assert codes == [201, 409, 409, 409]
    n = db.execute("SELECT count(*) c FROM appointments WHERE doctor_id=%s AND status='booked'",
                   (doc.id,)).fetchone()["c"]
    assert n == 1


def test_double_submit_rating_only_one(patient_with_profile, make_user, db):
    p = patient_with_profile()
    doc = make_user("doctor")
    book_now(db, p, doc.id)
    vid = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Flu"}).json()["id"]
    with ThreadPoolExecutor(3) as pool:
        codes = sorted(pool.map(lambda _: p.post(f"/visits/{vid}/feedback", json={"rating": 5}).status_code, range(3)))
    assert codes == [201, 409, 409]


def test_long_input_is_refused_not_crashing(patient_with_profile):
    p = patient_with_profile()
    long = "x" * 5000
    assert p.post(f"/patients/{p.pid}/allergies", json={"allergen": long}).status_code == 422
    assert p.put(f"/patients/{p.pid}", json={**PROFILE, "address": long}).status_code == 422
    assert p.post(f"/patients/{p.pid}/reports", data={"title": "t" * 201},
                  files={"file": ("a.png", b"\x89PNG\r\n\x1a\n")}).status_code == 422
    # Urdu text is stored and returned unchanged (user text is never translated)
    r = p.post(f"/patients/{p.pid}/conditions", json={"condition_name": "ذیابیطس"})
    assert r.status_code == 201 and r.json()["condition_name"] == "ذیابیطس"


def test_archived_walk_in_cannot_be_edited_by_reception(make_user, db):
    """FR-27: an archived record is read-only for everyone."""
    rec = make_user("receptionist")
    admin = make_user("admin")
    walk = {**PROFILE, "full_name": "Archived Walk In", "phone": "03119998887"}
    pid = rec.post("/patients", json={**walk, "confirm_duplicate": True}).json()["id"]
    assert admin.post(f"/admin/patients/{pid}/archive").status_code == 200
    r = rec.put(f"/patients/{pid}/details", json={**walk, "full_name": "Changed After Archive"})
    assert r.status_code in (403, 404, 409), r.text
    name = db.execute("SELECT full_name FROM patients WHERE id=%s", (pid,)).fetchone()["full_name"]
    assert name == "Archived Walk In"


def test_archived_patient_hidden_from_reception_search_and_doctor(make_user, patient_with_profile):
    rec = make_user("receptionist")
    admin = make_user("admin")
    p = patient_with_profile(full_name="Hidden Archived")
    doc = make_user("doctor")
    book(p, p.pid, doc.id, slot(9))
    admin.post(f"/admin/patients/{p.pid}/archive")
    assert all(x["id"] != p.pid for x in rec.get("/patients", params={"q": "Hidden Archived"}).json())
    assert all(x["id"] != p.pid for x in doc.get("/doctor/patients").json())
    assert doc.get(f"/patients/{p.pid}").status_code == 404
    assert rec.post(f"/patients/{p.pid}/appointments",
                    json={"doctor_id": doc.id, "start_time": slot(10)}).status_code == 404
