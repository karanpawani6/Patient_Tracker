"""Administration (Step 8A-8E): staff, hours, leave, affected appointments,
archive/restore, account passwords, access logs, feedback overview."""

from conftest import PASSWORD, login, unique_email
from test_care import book, slot


def test_only_admins(make_user):
    for role in ("patient", "caregiver", "doctor", "receptionist"):
        acc = make_user(role)
        for url in ("/admin/staff", "/admin/logs", "/admin/patients", "/admin/feedback",
                    "/admin/appointments/affected", "/admin/caregivers"):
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
