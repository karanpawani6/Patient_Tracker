"""Patient records, reports, caregivers, activity, reception (Steps 5A-5C)."""

from datetime import date, timedelta

from conftest import PROFILE

PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 100
PDF = b"%PDF-1.4\n" + b"0" * 100


def test_profile_create_view_update(patient_with_profile, db):
    p = patient_with_profile()
    assert p.patient["patient_code"].startswith("PT-")
    assert p.patient["age"] >= 30
    assert p.post("/patients/me", json=PROFILE).status_code == 409  # only once
    rec = p.get("/patients/me").json()
    assert rec["profile"]["id"] == p.pid and rec["conditions"] == []
    r = p.put(f"/patients/{p.pid}", json={**PROFILE, "blood_group": "A+"})
    assert r.status_code == 200 and r.json()["blood_group"] == "A+"
    assert db.execute("SELECT updated_by FROM patients WHERE id=%s", (p.pid,)).fetchone()["updated_by"] == p.id


def test_profile_validation(patient_with_profile):
    p = patient_with_profile()
    future = (date.today() + timedelta(days=2)).isoformat()
    for bad in ({"date_of_birth": future}, {"date_of_birth": "1850-01-01"},
                {"full_name": "   "}, {"gender": "x"}, {"blood_group": "Z"}):
        assert p.put(f"/patients/{p.pid}", json={**PROFILE, **bad}).status_code == 422, bad


def test_entries_add_edit_archive_and_history(patient_with_profile, db):
    p = patient_with_profile()
    r = p.post(f"/patients/{p.pid}/medications", json={"name": "Panadol", "dosage": "5 mg"})
    assert r.status_code == 201
    mid = r.json()["id"]
    assert r.json()["entered_by_name"] == "Ali Khan"
    r = p.put(f"/patients/{p.pid}/medications/{mid}", json={"name": "Panadol", "dosage": "10 mg"})
    assert r.status_code == 200 and r.json()["updated_by_name"] == "Ali Khan"
    assert p.post(f"/patients/{p.pid}/medications", json={
        "name": "X", "start_date": "2026-02-01", "end_date": "2026-01-01"}).status_code == 422
    assert p.post(f"/patients/{p.pid}/allergies", json={"allergen": " "}).status_code == 422
    assert p.delete(f"/patients/{p.pid}/medications/{mid}").status_code == 204
    # archived, not deleted (FR-27); gone from the record; second archive 404
    assert db.execute("SELECT is_archived FROM medications WHERE id=%s", (mid,)).fetchone()["is_archived"]
    assert p.get("/patients/me").json()["medications"] == []
    assert p.delete(f"/patients/{p.pid}/medications/{mid}").status_code == 404
    acts = p.get(f"/patients/{p.pid}/activity").json()
    actions = [a["action"] for a in acts]
    assert actions[:3] == ["archive_medications", "edit_medications", "add_medications"]
    assert "dose" in acts[1]["details"] or "dosage: 5 mg → 10 mg" in acts[1]["details"]
    assert not any(a.startswith(("view_", "denied:")) for a in actions)


def test_nfr03_strangers_are_refused_and_logged(patient_with_profile, make_user, db):
    p = patient_with_profile()
    other = patient_with_profile(full_name="Other Person")
    stranger_doctor = make_user("doctor")
    caregiver = make_user("caregiver")
    receptionist = make_user("receptionist")
    for acc in (other, stranger_doctor, caregiver, receptionist):
        assert acc.get(f"/patients/{p.pid}").status_code == 403
        assert acc.get(f"/patients/{p.pid}/visits").status_code == 403
    assert p.get("/patients/999999").status_code == 404
    n = db.execute("SELECT count(*) c FROM access_logs WHERE patient_id=%s AND action LIKE 'denied:%%'",
                   (p.pid,)).fetchone()["c"]
    assert n >= 8


def test_reports_upload_rules_link_and_archive(patient_with_profile, client, db):
    p = patient_with_profile()
    up = lambda data, title="Blood test", name="x.png": p.post(
        f"/patients/{p.pid}/reports", data={"title": title}, files={"file": (name, data)})
    r = up(PNG)
    assert r.status_code == 201 and r.json()["file_type"] == "png"
    rid = r.json()["id"]
    assert up(PDF, name="x.exe").json()["file_type"] == "pdf"   # type from content
    assert up(b"MZ fake exe", name="virus.pdf").status_code == 415
    assert up(b"").status_code == 422
    assert up(PNG, title="   ").status_code == 422
    assert up(b"%PDF-" + b"0" * (5 * 1024 * 1024)).status_code == 413
    link = p.post(f"/patients/{p.pid}/reports/{rid}/link").json()
    assert link["expires_in_seconds"] == 120
    f = client.get(link["url"].replace("http://testserver", ""))
    assert f.status_code == 200 and f.content == PNG
    assert f.headers["content-type"] == "image/png"
    assert f.headers["content-disposition"].startswith("inline")
    # Migration 010: the file is in the database, not on disk.
    row = db.execute("SELECT r.file_path, length(f.data) AS size FROM reports r "
                     "JOIN report_files f ON f.report_id = r.id WHERE r.id = %s", (rid,)).fetchone()
    assert row["file_path"] is None and row["size"] == len(PNG)
    # a login token is not a report link
    assert client.get("/reports/file", params={"token": p.token}).status_code == 401
    assert p.delete(f"/patients/{p.pid}/reports/{rid}").status_code == 204
    assert client.get(link["url"].replace("http://testserver", "")).status_code == 404


def test_caregiver_link_flow(patient_with_profile, make_user):
    p = patient_with_profile()
    cg = make_user("caregiver")
    code = p.patient["patient_code"]
    r = cg.post("/caregiver-links", json={"patient_code": code.lower() + " ", "relationship": "son"})
    assert r.status_code == 201 and r.json()["patient_name"] is None  # hidden until approved
    lid = r.json()["id"]
    assert cg.post("/caregiver-links", json={"patient_code": code}).status_code == 409
    assert cg.post("/caregiver-links", json={"patient_code": "PT-999999"}).status_code == 404
    assert cg.get(f"/patients/{p.pid}").status_code == 403
    assert cg.patch(f"/caregiver-links/{lid}", json={"status": "approved"}).status_code == 409
    assert p.patch(f"/caregiver-links/{lid}", json={"status": "approved"}).status_code == 200
    assert cg.get(f"/patients/{p.pid}").status_code == 200
    # caregiver updates the record (FR-08: recorded as entered by them)
    r = cg.post(f"/patients/{p.pid}/allergies", json={"allergen": "Peanuts"})
    assert r.json()["entered_by"] == cg.id
    assert p.patch(f"/caregiver-links/{lid}", json={"status": "removed"}).status_code == 200
    assert cg.get(f"/patients/{p.pid}").status_code == 403
    # another patient cannot touch this link
    stranger = patient_with_profile(full_name="Stranger")
    assert stranger.patch(f"/caregiver-links/{lid}", json={"status": "approved"}).status_code == 404


def test_walk_in_duplicate_warning_search_and_edit(make_user, patient_with_profile):
    rec = make_user("receptionist")
    rec2 = make_user("receptionist")
    walk = {**PROFILE, "full_name": "Walk In Person", "phone": "03001112223"}
    r = rec.post("/patients", json=walk)
    assert r.status_code == 201 and r.json()["has_account"] is False
    pid = r.json()["id"]
    dup = rec.post("/patients", json={**walk, "full_name": "Somebody Else", "phone": "+923001112223"})
    assert dup.status_code == 409 and "same phone number" in dup.json()["detail"]["matches"][0]["match_reasons"]
    assert rec.post("/patients", json={**walk, "confirm_duplicate": True}).status_code == 201
    # search by code, name, phone digits; % is literal
    code = r.json()["patient_code"]
    assert any(x["id"] == pid for x in rec.get("/patients", params={"q": code}).json())
    assert any(x["id"] == pid for x in rec.get("/patients", params={"q": "walk in"}).json())
    assert any(x["id"] == pid for x in rec.get("/patients", params={"q": "300-111"}).json())
    assert rec.get("/patients", params={"q": "%"}).json() == []
    # receptionist never sees medical data
    assert rec.get(f"/patients/{pid}").status_code == 403
    assert rec.post(f"/patients/{pid}/allergies", json={"allergen": "Dust"}).status_code == 403
    # edits: only own walk-ins
    assert rec.put(f"/patients/{pid}/details", json={**walk, "full_name": "Walk In Fixed"}).status_code == 200
    assert rec2.put(f"/patients/{pid}/details", json=walk).status_code == 403
    app_patient = patient_with_profile()
    assert rec.put(f"/patients/{app_patient.pid}/details", json=walk).status_code == 403
    # patients cannot use reception endpoints
    assert app_patient.get("/patients").status_code == 403
