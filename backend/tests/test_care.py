"""Appointments, doctor access, visits, ratings, reminders (Steps 6, 7, 8D)."""

from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import psycopg
import pytest

from conftest import PROFILE

KHI = ZoneInfo("Asia/Karachi")


def slot(days: int = 1, hour: int = 10, minute: int = 0) -> str:
    day = datetime.now(KHI).date() + timedelta(days=days)
    return datetime(day.year, day.month, day.day, hour, minute, tzinfo=KHI).isoformat()


def book(acc, pid, doctor_id, when):
    return acc.post(f"/patients/{pid}/appointments", json={"doctor_id": doctor_id, "start_time": when})


def book_now(db, acc, doctor_id) -> int:
    """A booked appointment starting right now (today, clinic time), put
    straight into the test database so visit tests work at any hour."""
    return db.execute(
        "INSERT INTO appointments (patient_id, doctor_id, start_time, end_time, booked_by) "
        "VALUES (%s, %s, now(), now() + interval '30 minutes', %s) RETURNING id",
        (acc.pid, doctor_id, acc.id),
    ).fetchone()["id"]


def test_booking_rules(patient_with_profile, make_user, db):
    p = patient_with_profile()
    doc = make_user("doctor")
    docs = p.get("/doctors").json()
    assert any(d["id"] == doc.id for d in docs)
    assert all("email" not in d for d in docs)
    s = p.get(f"/doctors/{doc.id}/slots", params={"day": slot(2)[:10]}).json()
    assert s["slot_minutes"] == 30 and len(s["free"]) == 47
    assert p.get(f"/doctors/{doc.id}/slots", params={"day": slot(-1)[:10]}).status_code == 422
    assert p.get(f"/doctors/{doc.id}/slots", params={"day": slot(61)[:10]}).status_code == 422

    r = book(p, p.pid, doc.id, slot(2))
    assert r.status_code == 201 and r.json()["status"] == "booked"
    other = patient_with_profile(full_name="Second Patient")
    assert book(other, other.pid, doc.id, slot(2)).status_code == 409          # double booking
    assert book(p, p.pid, doc.id, slot(2, 10, 15)).status_code == 422           # not on a slot
    assert book(p, p.pid, doc.id, slot(-1)).status_code == 422                  # past
    assert book(p, p.pid, doc.id, slot(2)[:19]).status_code == 422              # no time zone
    assert book(p, p.pid, 999999, slot(3)).status_code == 404
    doc2 = make_user("doctor")
    assert book(p, p.pid, doc2.id, slot(2)).status_code == 409                  # patient busy
    assert slot(2) not in [datetime.fromisoformat(x).astimezone(KHI).isoformat()
                           for x in p.get(f"/doctors/{doc.id}/slots", params={"day": slot(2)[:10]}).json()["free"]]
    # leave blocks booking
    db.execute("INSERT INTO doctor_leaves (doctor_id, start_date, end_date, created_by) VALUES (%s,%s,%s,%s)",
               (doc2.id, slot(5)[:10], slot(5)[:10], doc2.id))
    assert book(p, p.pid, doc2.id, slot(5)).status_code == 422


def test_one_booking_per_doctor_per_day(patient_with_profile, make_user):
    p = patient_with_profile()
    doc = make_user("doctor")
    first = book(p, p.pid, doc.id, slot(4, 10))
    assert first.status_code == 201
    r = book(p, p.pid, doc.id, slot(4, 15))                          # same doctor, same day
    assert r.status_code == 409 and "on this day" in r.json()["detail"]
    assert book(p, p.pid, doc.id, slot(5, 15)).status_code == 201    # next day is fine
    doc2 = make_user("doctor")
    assert book(p, p.pid, doc2.id, slot(4, 15)).status_code == 201   # other doctor, same day
    # after cancelling, the same day can be booked again
    assert p.post(f"/appointments/{first.json()['id']}/cancel").status_code == 200
    assert book(p, p.pid, doc.id, slot(4, 16)).status_code == 201


def test_one_visit_per_booking_and_edit(patient_with_profile, make_user, db):
    p = patient_with_profile()
    doc = make_user("doctor")
    book(p, p.pid, doc.id, slot(6))                       # booked, but not today
    assert doc.get(f"/patients/{p.pid}/visits/open-appointment").json()["appointment_id"] is None
    r = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Flu"})
    assert r.status_code == 409 and "no booked appointment today" in r.json()["detail"]

    appt_id = book_now(db, p, doc.id)
    assert doc.get(f"/patients/{p.pid}/visits/open-appointment").json()["appointment_id"] == appt_id
    assert p.get(f"/patients/{p.pid}/visits/open-appointment").status_code == 403  # doctors only
    vid = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Flu"}).json()["id"]
    # the booking is used up: no "Add visit", and a second visit is refused
    assert doc.get(f"/patients/{p.pid}/visits/open-appointment").json()["appointment_id"] is None
    assert doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Again"}).status_code == 409
    assert db.execute("SELECT count(*) c FROM visits WHERE appointment_id=%s",
                      (appt_id,)).fetchone()["c"] == 1

    # edit = a new version linked to the old one; only the latest can be edited
    e1 = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Viral flu", "corrects_visit_id": vid})
    assert e1.status_code == 201
    old = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "x", "corrects_visit_id": vid})
    assert old.status_code == 409
    e2 = doc.post(f"/patients/{p.pid}/visits",
                  json={"diagnosis": "Viral flu, mild", "corrects_visit_id": e1.json()["id"]})
    assert e2.status_code == 201
    # another doctor the patient booked may read, but not edit this doctor's visit
    doc2 = make_user("doctor")
    assert book(p, p.pid, doc2.id, slot(6, 12)).status_code == 201
    assert doc2.get(f"/patients/{p.pid}/visits").status_code == 200
    r = doc2.post(f"/patients/{p.pid}/visits",
                  json={"diagnosis": "y", "corrects_visit_id": e2.json()["id"]})
    assert r.status_code == 403


def test_cancel_and_doctor_access_follows_booking(patient_with_profile, make_user):
    p = patient_with_profile()
    doc = make_user("doctor")
    assert doc.get(f"/patients/{p.pid}").status_code == 403
    appt = book(p, p.pid, doc.id, slot(3)).json()
    assert doc.get(f"/patients/{p.pid}").status_code == 200
    assert [x["id"] for x in doc.get("/doctor/patients").json()] == [p.pid]
    day = doc.get("/doctor/appointments", params={"day": slot(3)[:10]}).json()
    assert [a["id"] for a in day] == [appt["id"]]
    # doctors may not cancel; another patient may not either
    assert doc.post(f"/appointments/{appt['id']}/cancel").status_code == 403
    assert p.post(f"/appointments/{appt['id']}/cancel").status_code == 200
    assert p.post(f"/appointments/{appt['id']}/cancel").status_code == 409
    assert doc.get(f"/patients/{p.pid}").status_code == 403  # access goes with the booking


def test_doctor_limits_on_record(patient_with_profile, make_user):
    p = patient_with_profile()
    doc = make_user("doctor")
    book(p, p.pid, doc.id, slot(4))
    assert doc.put(f"/patients/{p.pid}", json=PROFILE).status_code == 403
    cid = doc.post(f"/patients/{p.pid}/conditions", json={"condition_name": "Asthma"}).json()["id"]
    assert doc.put(f"/patients/{p.pid}/conditions/{cid}", json={"condition_name": "Asthma", "notes": "mild"}).status_code == 200
    assert doc.delete(f"/patients/{p.pid}/conditions/{cid}").status_code == 403
    assert p.delete(f"/patients/{p.pid}/conditions/{cid}").status_code == 204


def test_visits_allergy_warning_correction_append_only(patient_with_profile, make_user, db):
    p = patient_with_profile()
    doc = make_user("doctor")
    # booked today: the visit completes it
    appt_id = book_now(db, p, doc.id)
    p.post(f"/patients/{p.pid}/allergies", json={"allergen": "Penicillin", "severity": "severe"})
    cid = p.post(f"/patients/{p.pid}/conditions", json={"condition_name": "Asthma"}).json()["id"]
    visit = {"diagnosis": "Chest infection",
             "prescriptions": [{"medicine_name": "Penicillin V 250 mg", "dosage": "250 mg", "frequency": "x3"}],
             "condition_ids": [cid]}
    assert p.post(f"/patients/{p.pid}/visits", json=visit).status_code == 403    # only doctors
    w = doc.post(f"/patients/{p.pid}/visits", json=visit)
    assert w.status_code == 409 and w.json()["detail"]["warnings"][0]["allergen"] == "Penicillin"
    assert db.execute("SELECT count(*) c FROM visits WHERE patient_id=%s", (p.pid,)).fetchone()["c"] == 0
    v = doc.post(f"/patients/{p.pid}/visits", json={**visit, "acknowledge_allergy_warning": True})
    assert v.status_code == 201
    vid = v.json()["id"]
    assert v.json()["conditions"][0]["id"] == cid
    assert db.execute("SELECT status FROM appointments WHERE id=%s", (appt_id,)).fetchone()["status"] == "completed"
    other = patient_with_profile(full_name="Someone Else")
    ocid = other.post(f"/patients/{other.pid}/conditions", json={"condition_name": "X"}).json()["id"]
    assert doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "d", "condition_ids": [ocid]}).status_code == 422
    c = doc.post(f"/patients/{p.pid}/visits", json={"diagnosis": "Bronchitis", "corrects_visit_id": vid})
    assert c.status_code == 201
    visits = p.get(f"/patients/{p.pid}/visits").json()
    assert [x["id"] for x in visits][0] == c.json()["id"]                       # newest first
    assert next(x for x in visits if x["id"] == vid)["corrected_by_visit_ids"] == [c.json()["id"]]
    with pytest.raises(psycopg.errors.RaiseException):
        db.execute("UPDATE visits SET diagnosis='x' WHERE id=%s", (vid,))
    with pytest.raises(psycopg.errors.RaiseException):
        db.execute("DELETE FROM prescriptions WHERE visit_id=%s", (vid,))

    # ratings: once, original visits only, hidden from the doctor
    assert p.post(f"/visits/{c.json()['id']}/feedback", json={"rating": 5}).status_code == 409
    assert p.post(f"/visits/{vid}/feedback", json={"rating": 6}).status_code == 422
    assert p.post(f"/visits/{vid}/feedback", json={"rating": 4, "comment": "ok"}).status_code == 201
    assert p.post(f"/visits/{vid}/feedback", json={"rating": 5}).status_code == 409
    assert other.post(f"/visits/{vid}/feedback", json={"rating": 1}).status_code == 403
    assert all(x["feedback"] is None for x in doc.get(f"/patients/{p.pid}/visits").json())
    assert next(x for x in p.get(f"/patients/{p.pid}/visits").json() if x["id"] == vid)["feedback"]["rating"] == 4


def test_reminders_banner_and_email_claims(patient_with_profile, make_user, db, capsys):
    from reminders import send_due_reminders
    p = patient_with_profile()
    doc = make_user("doctor")
    cg = make_user("caregiver")
    lid = cg.post("/caregiver-links", json={"patient_code": p.patient["patient_code"]}).json()["id"]
    p.patch(f"/caregiver-links/{lid}", json={"status": "approved"})
    now = datetime.now(KHI)
    ids = []
    for hours in (1, 10, 30):  # 2-hour, 24-hour, none yet
        ids.append(db.execute(
            "INSERT INTO appointments (patient_id, doctor_id, start_time, end_time, booked_by) "
            "VALUES (%s,%s,%s,%s,%s) RETURNING id",
            (p.pid, doc.id, now + timedelta(hours=hours, minutes=7),
             now + timedelta(hours=hours, minutes=37), p.id)).fetchone()["id"])
    banner = {a["id"] for a in p.get("/reminders").json()}
    assert banner == set(ids[:2])
    assert {a["id"] for a in cg.get("/reminders").json()} == set(ids[:2])
    capsys.readouterr()
    send_due_reminders()
    out = capsys.readouterr().out
    assert out.count(f"To: {p.user['email']}") == 2 and out.count(f"To: {cg.user['email']}") == 2
    flags = {r["id"]: (r["reminder_sent"], r["reminder_2h_sent"]) for r in db.execute(
        "SELECT id, reminder_sent, reminder_2h_sent FROM appointments WHERE id = ANY(%s)", (ids,)).fetchall()}
    assert flags == {ids[0]: (True, True), ids[1]: (True, False), ids[2]: (False, False)}
    send_due_reminders()  # nothing twice
    assert p.user["email"] not in capsys.readouterr().out


def test_reminders_within_hours_for_phone_notifications(patient_with_profile, make_user, db):
    """Step 9F: the Android app asks for more than 24 hours ahead so it can
    set phone notifications in advance; the banner default stays 24 hours."""
    p = patient_with_profile()
    doc = make_user("doctor")
    now = datetime.now(KHI)
    ids = [db.execute(
        "INSERT INTO appointments (patient_id, doctor_id, start_time, end_time, booked_by) "
        "VALUES (%s,%s,%s,%s,%s) RETURNING id",
        (p.pid, doc.id, now + timedelta(days=d), now + timedelta(days=d, minutes=30), p.id),
    ).fetchone()["id"] for d in (0.5, 3, 70)]
    assert [a["id"] for a in p.get("/reminders").json()] == ids[:1]
    assert [a["id"] for a in p.get("/reminders?within_hours=1440").json()] == ids[:2]
    assert p.get("/reminders?within_hours=0").status_code == 422
    assert p.get("/reminders?within_hours=1441").status_code == 422
    assert doc.get("/reminders?within_hours=48").status_code == 403


def test_clock_is_12_hour():
    """Times people read (emails, activity history) are 12-hour with AM/PM."""
    from datetime import time
    from schedule import clock
    assert [clock(time(h, m)) for h, m in [(0, 0), (9, 30), (12, 0), (17, 0), (23, 0)]] == [
        "12:00 AM", "9:30 AM", "12:00 PM", "5:00 PM", "11:00 PM"]
