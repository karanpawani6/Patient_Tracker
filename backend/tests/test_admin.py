"""Administration (Step 8A-8E): staff, hours, leave, affected appointments,
archive/restore, account passwords, access logs, feedback overview."""

from datetime import datetime, timedelta

import pytest

from conftest import PASSWORD, login, unique_email, unique_phone
from test_care import KHI, book, slot


def test_only_admins(make_user):
    for role in ("patient", "caregiver", "doctor", "receptionist"):
        acc = make_user(role)
        for url in ("/admin/staff", "/admin/logs", "/admin/patients", "/admin/feedback",
                    "/admin/appointments/affected", "/admin/appointments/today",
                    "/admin/caregivers"):
            assert acc.get(url).status_code == 403, (role, url)


def test_staff_accounts(make_user, client):
    admin = make_user("admin")
    email = unique_email("doc")
    r = admin.post("/admin/staff", json={"full_name": "Dr New", "email": email, "password": PASSWORD,
                                         "role": "doctor", "specialization": "Skin", "license_number": "LIC-" + email[:8]})
    assert r.status_code == 201
    did = r.json()["id"]
    assert len(admin.get(f"/admin/staff/{did}/hours").json()) == 6          # Mon-Sat default
    assert admin.post("/admin/staff", json={"full_name": "Dr Two", "email": unique_email(), "password": PASSWORD,
                                            "role": "doctor"}).status_code == 422   # needs details
    assert admin.post("/admin/staff", json={"full_name": "Dup", "email": email, "password": PASSWORD,
                                            "role": "receptionist"}).status_code == 409
    assert admin.post("/admin/staff", json={"full_name": "Boss", "email": unique_email(), "password": PASSWORD,
                                            "role": "admin"}).status_code == 422
    doc = login(client, email)
    assert admin.post(f"/admin/staff/{did}/deactivate").status_code == 200
    assert doc.get("/auth/me").status_code == 401
    assert admin.post(f"/admin/staff/{did}/activate").status_code == 200
    assert admin.post(f"/admin/staff/{did}/password", json={"new_password": "brandnew123"}).status_code == 204
    login(client, email, "brandnew123")
    # staff endpoints never touch patients or admins
    p = make_user("patient")
    assert admin.post(f"/admin/staff/{p.id}/deactivate").status_code == 404
    assert admin.post(f"/admin/staff/{admin.id}/password", json={"new_password": "x" * 8}).status_code == 404


def test_hours_leave_and_affected_appointments(make_user, patient_with_profile):
    admin = make_user("admin")
    p = patient_with_profile()
    doc = make_user("doctor")
    doc2 = make_user("doctor")
    a1 = book(p, p.pid, doc.id, slot(3, 10)).json()
    a2 = book(p, p.pid, doc.id, slot(4, 10)).json()
    bad = admin.put(f"/admin/staff/{doc.id}/hours", json=[
        {"weekday": 0, "start_time": "09:00", "end_time": "08:00"}])
    assert bad.status_code == 422
    dupday = admin.put(f"/admin/staff/{doc.id}/hours", json=[
        {"weekday": 0, "start_time": "09:00", "end_time": "10:00"},
        {"weekday": 0, "start_time": "11:00", "end_time": "12:00"}])
    assert dupday.status_code == 422
    r = admin.post(f"/admin/staff/{doc.id}/leaves", json={"start_date": slot(3)[:10], "end_date": slot(3)[:10]})
    assert r.status_code == 201
    leave_id = r.json()["id"]
    assert admin.post(f"/admin/staff/{doc.id}/leaves", json={"start_date": slot(-3)[:10], "end_date": slot(-2)[:10]}).status_code == 422
    affected = {a["id"]: a["problem"] for a in admin.get("/admin/appointments/affected").json()}
    assert affected.get(a1["id"]) == "The doctor is on leave that day" and a2["id"] not in affected
    alts = [d["id"] for d in admin.get(f"/admin/appointments/{a1['id']}/alternatives").json()]
    assert doc2.id in alts and doc.id not in alts
    # a doctor the patient already sees that day is not offered, and a move to them is refused
    doc3 = make_user("doctor")
    a3 = book(p, p.pid, doc3.id, slot(3, 14)).json()
    alts = [d["id"] for d in admin.get(f"/admin/appointments/{a1['id']}/alternatives").json()]
    assert doc3.id not in alts
    assert admin.post(f"/admin/appointments/{a1['id']}/move", json={"doctor_id": doc3.id}).status_code == 409
    assert p.post(f"/appointments/{a3['id']}/cancel").status_code == 200
    m = admin.post(f"/admin/appointments/{a1['id']}/move", json={"doctor_id": doc2.id})
    assert m.status_code == 200 and m.json()["doctor_id"] == doc2.id
    assert doc2.get(f"/patients/{p.pid}").status_code == 200
    assert admin.post(f"/admin/leaves/{leave_id}/remove").status_code == 204
    assert admin.post(f"/admin/leaves/{leave_id}/remove").status_code == 404
    # deactivating the doctor makes their bookings affected; admin cancels one
    admin.post(f"/admin/staff/{doc.id}/deactivate")
    affected = {a["id"]: a["problem"] for a in admin.get("/admin/appointments/affected").json()}
    assert affected[a2["id"]] == "The doctor's account is deactivated"
    assert admin.post(f"/appointments/{a2['id']}/cancel").status_code == 200
    # once cancelled it leaves the "Needs attention" list
    assert a2["id"] not in [a["id"] for a in admin.get("/admin/appointments/affected").json()]
    assert p.get("/doctors").json() and doc.id not in [d["id"] for d in p.get("/doctors").json()]


def test_archive_and_restore_patient(make_user, patient_with_profile, client, db):
    admin = make_user("admin")
    p = patient_with_profile()
    doc = make_user("doctor")
    appt = book(p, p.pid, doc.id, slot(6)).json()
    r = admin.post(f"/admin/patients/{p.pid}/archive")
    assert r.status_code == 200 and r.json()["cancelled_appointments"] == 1
    assert db.execute("SELECT status FROM appointments WHERE id=%s", (appt["id"],)).fetchone()["status"] == "cancelled"
    assert client.post("/auth/login", json={"identifier": p.user["email"], "password": PASSWORD}).status_code == 403
    assert admin.get(f"/patients/{p.pid}").status_code == 200                       # admin reads
    assert admin.get(f"/patients/{p.pid}/visits").status_code == 200
    assert admin.post(f"/patients/{p.pid}/allergies", json={"allergen": "Dust"}).status_code == 409  # read-only
    assert admin.post(f"/admin/patients/{p.pid}/archive").status_code == 409
    assert any(x["id"] == p.pid for x in admin.get("/admin/patients", params={"archived": True}).json())
    assert admin.post(f"/admin/patients/{p.pid}/restore").status_code == 200
    login(client, p.user["email"])
    assert admin.post(f"/admin/patients/{p.pid}/restore").status_code == 409


def test_admin_sets_patient_and_caregiver_password(make_user, client):
    admin = make_user("admin")
    p = make_user("patient")
    cg = make_user("caregiver")
    for acc in (p, cg):
        assert admin.post(f"/admin/accounts/{acc.id}/password", json={"new_password": "fresh12345"}).status_code == 204
        login(client, acc.user["email"], "fresh12345")
    doc = make_user("doctor")
    assert admin.post(f"/admin/accounts/{doc.id}/password", json={"new_password": "fresh12345"}).status_code == 404
    assert admin.post(f"/admin/accounts/{p.id}/password", json={"new_password": "short"}).status_code == 422


def test_logs_viewer_and_feedback_overview(make_user, patient_with_profile):
    admin = make_user("admin")
    p = patient_with_profile()
    stranger = make_user("doctor")
    stranger.get(f"/patients/{p.pid}")
    logs = admin.get("/admin/logs", params={"patient_id": p.pid}).json()
    assert {"create_profile", "denied:view_record"} <= {l["action"] for l in logs}
    denied = admin.get("/admin/logs", params={"only_denied": True, "patient_id": p.pid}).json()
    assert denied and all(l["kind"] == "denied" for l in denied)
    page1 = admin.get("/admin/logs", params={"limit": 2}).json()
    page2 = admin.get("/admin/logs", params={"limit": 2, "before_id": page1[-1]["id"]}).json()
    assert page2 and page2[0]["id"] < page1[-1]["id"]
    assert admin.get("/admin/logs", params={"user_q": "%"}).json() == []
    fb = admin.get("/admin/feedback").json()
    assert any(d["doctor_id"] == stranger.id and d["average"] is None for d in fb["doctors"])


def test_today_tab_and_admin_cancel(make_user, patient_with_profile, db, capsys):
    """Admin "Today" tab: every appointment of today, in time order; the
    admin cancels one, the slot is free again and the patient is emailed."""
    now = datetime.now(KHI)
    soon = (now + timedelta(minutes=5)).replace(second=0, microsecond=0)
    if soon.date() != now.date():
        pytest.skip("too close to midnight in Karachi")
    admin = make_user("admin")
    p = patient_with_profile()
    doc = make_user("doctor")

    def insert(start, status="booked"):
        return db.execute(
            "INSERT INTO appointments (patient_id, doctor_id, start_time, end_time, booked_by, status) "
            "VALUES (%s, %s, %s, %s, %s, %s) RETURNING id",
            (p.pid, doc.id, start, start + timedelta(minutes=30), p.id, status),
        ).fetchone()["id"]

    upcoming = insert(soon)
    earlier = insert(soon - timedelta(minutes=1), "cancelled")
    tomorrow = book(p, p.pid, doc.id, slot(1, 10)).json()["id"]

    today = admin.get("/admin/appointments/today")
    assert today.status_code == 200
    ids = [a["id"] for a in today.json()]
    assert upcoming in ids and earlier in ids and tomorrow not in ids
    assert ids.index(earlier) < ids.index(upcoming)          # time order

    capsys.readouterr()
    r = admin.post(f"/appointments/{upcoming}/cancel")
    assert r.status_code == 200 and r.json()["status"] == "cancelled"
    out = capsys.readouterr().out
    assert f"To: {p.user['email']}" in out and "cancelled by the clinic" in out
    # cancelled appointments cannot be cancelled again
    assert admin.post(f"/appointments/{upcoming}/cancel").status_code == 409
    # the slot is free: the same doctor and time can be booked again
    insert(soon)
    # still listed today, now as cancelled
    statuses = {a["id"]: a["status"] for a in admin.get("/admin/appointments/today").json()}
    assert statuses[upcoming] == "cancelled"

    # When the patient cancels themselves, no email is sent.
    capsys.readouterr()
    assert p.post(f"/appointments/{tomorrow}/cancel").status_code == 200
    assert "cancelled by the clinic" not in capsys.readouterr().out


def test_admin_removes_caregiver_access(make_user, patient_with_profile, db):
    admin = make_user("admin")
    p = patient_with_profile()
    p2 = patient_with_profile(full_name="Other Patient")
    cg = make_user("caregiver")
    lid = cg.post("/caregiver-links", json={"patient_code": p.patient["patient_code"],
                                            "relationship": "son"}).json()["id"]
    assert p.patch(f"/caregiver-links/{lid}", json={"status": "approved"}).status_code == 200
    pending = cg.post("/caregiver-links", json={"patient_code": p2.patient["patient_code"]}).json()["id"]
    assert cg.get(f"/patients/{p.pid}").status_code == 200

    # only admins
    for acc in (p, cg):
        assert acc.get(f"/admin/caregivers/{cg.id}/links").status_code == 403
        assert acc.post(f"/admin/caregiver-links/{lid}/remove").status_code == 403

    links = admin.get(f"/admin/caregivers/{cg.id}/links").json()
    assert [(l["id"], l["status"]) for l in links] == [(lid, "approved"), (pending, "pending")]
    assert admin.get(f"/admin/caregivers/{p.id}/links").status_code == 404   # not a caregiver

    r = admin.post(f"/admin/caregiver-links/{lid}/remove")
    assert r.status_code == 200 and r.json()["status"] == "removed"
    # access is gone at once
    assert cg.get(f"/patients/{p.pid}").status_code == 403
    # cannot remove twice; a pending request can be removed too
    assert admin.post(f"/admin/caregiver-links/{lid}/remove").status_code == 404
    assert admin.post(f"/admin/caregiver-links/{pending}/remove").status_code == 200
    assert admin.get(f"/admin/caregivers/{cg.id}/links").json() == []
    # the row stays (removed, not deleted) and the patient's history shows it
    assert db.execute("SELECT status FROM caregiver_links WHERE id = %s", (lid,)).fetchone()["status"] == "removed"
    activity = p.get(f"/patients/{p.pid}/activity").json()
    assert any(a["description"] == "removed caregiver access" and a["user_role"] == "admin"
               for a in activity)
    # the caregiver can ask again later
    again = cg.post("/caregiver-links", json={"patient_code": p.patient["patient_code"]})
    assert again.status_code == 201


def test_admin_edits_and_deactivates_caregiver(client, make_user, patient_with_profile, db):
    admin = make_user("admin")
    cg = make_user("caregiver", name="Omar Typo")
    p = patient_with_profile()
    lid = cg.post("/caregiver-links", json={"patient_code": p.patient["patient_code"]}).json()["id"]
    p.patch(f"/caregiver-links/{lid}", json={"status": "approved"})
    other = make_user("patient")
    phone = unique_phone()

    # only admins; only caregiver accounts
    assert cg.put(f"/admin/caregivers/{cg.id}", json={"full_name": "X Y"}).status_code == 403
    assert admin.put(f"/admin/caregivers/{other.id}", json={"full_name": "X Y"}).status_code == 404

    r = admin.put(f"/admin/caregivers/{cg.id}", json={"full_name": "Omar Khan", "phone": phone})
    assert r.status_code == 200 and r.json()["full_name"] == "Omar Khan" and r.json()["phone"] == phone
    assert cg.get("/auth/me").json()["full_name"] == "Omar Khan"
    assert login(client, phone).id == cg.id
    # a phone that is taken is refused
    p.post("/auth/me/change-phone", json={"new_phone": unique_phone(), "password": PASSWORD})
    taken = p.get("/auth/me").json()["phone"]
    assert admin.put(f"/admin/caregivers/{cg.id}", json={"full_name": "Omar Khan", "phone": taken}).status_code == 409
    logged = db.execute("SELECT details FROM access_logs WHERE action = 'edit_caregiver' "
                        "AND user_id = %s ORDER BY id DESC LIMIT 1", (admin.id,)).fetchone()
    assert "Omar Typo → Omar Khan" in logged["details"]

    # deactivate: logged out at once, cannot log in, cannot open the patient
    r = admin.post(f"/admin/caregivers/{cg.id}/deactivate")
    assert r.status_code == 200 and r.json()["is_active"] is False
    assert cg.get("/auth/me").status_code == 401
    assert client.post("/auth/login", json={"identifier": phone, "password": PASSWORD}).status_code == 403
    # activate: back in, and the approved link works again
    assert admin.post(f"/admin/caregivers/{cg.id}/activate").json()["is_active"] is True
    again = login(client, phone)
    assert again.get(f"/patients/{p.pid}").status_code == 200
    assert admin.post(f"/admin/caregivers/{p.id}/deactivate").status_code == 404


def test_phone_only_caregiver_keeps_a_phone(client, make_user):
    admin = make_user("admin")
    phone = unique_phone()
    r = client.post("/auth/register", json={"full_name": "Phone Only", "phone": phone,
                                            "password": PASSWORD, "role": "caregiver"})
    cid = r.json()["id"]
    bad = admin.put(f"/admin/caregivers/{cid}", json={"full_name": "Phone Only", "phone": None})
    assert bad.status_code == 400
