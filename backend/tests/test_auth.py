"""Registration, login, lock, session, preferences, forgot password (FR-01..03)."""

from conftest import PASSWORD, login, unique_email, unique_phone


def test_register_and_login_with_email_and_phone(client, db):
    email, phone = unique_email(), unique_phone()
    r = client.post("/auth/register", json={
        "full_name": "Sara", "email": email, "phone": phone,
        "password": PASSWORD, "role": "patient"})
    assert r.status_code == 201
    assert "password_hash" not in r.json()
    assert r.json()["email_verified"] is False
    db.execute("UPDATE users SET email_verified = TRUE WHERE id = %s", (r.json()["id"],))
    assert login(client, email.upper()).user["email"] == email  # case-insensitive
    assert login(client, phone).user["phone"] == phone


def test_register_rules(client):
    email = unique_email()
    ok = {"full_name": "Sara", "email": email, "password": PASSWORD, "role": "patient"}
    assert client.post("/auth/register", json=ok).status_code == 201
    # duplicate email, even with other capitals
    assert client.post("/auth/register", json={**ok, "email": email.upper()}).status_code == 409
    # staff roles cannot self-register (FR-01, FR-23)
    for role in ("doctor", "admin", "receptionist"):
        r = client.post("/auth/register", json={**ok, "email": unique_email(), "role": role})
        assert r.status_code == 422
    # no email and no phone, short password, bad phone, very long name
    assert client.post("/auth/register", json={**ok, "email": None}).status_code == 422
    assert client.post("/auth/register", json={**ok, "email": unique_email(), "password": "short"}).status_code == 422
    assert client.post("/auth/register", json={**ok, "email": None, "phone": "12345"}).status_code == 422
    assert client.post("/auth/register", json={**ok, "email": unique_email(), "full_name": "x" * 101}).status_code == 422


def test_wrong_password_locks_after_five(client):
    email = unique_email()
    client.post("/auth/register", json={"full_name": "Lock Me", "email": email,
                                        "password": PASSWORD, "role": "patient"})
    codes = [client.post("/auth/login", json={"identifier": email, "password": "wrong-pass"}).status_code
             for _ in range(5)]
    assert codes == [401, 401, 401, 401, 423]
    # even the right password is refused while locked
    assert client.post("/auth/login", json={"identifier": email, "password": PASSWORD}).status_code == 423
    # unknown account: same 401 as a wrong password
    r = client.post("/auth/login", json={"identifier": unique_email(), "password": "x" * 8})
    assert r.status_code == 401 and r.json()["detail"] == "Incorrect email/phone or password"


def test_me_and_bad_tokens(client, make_user):
    acc = make_user("caregiver")
    assert acc.get("/auth/me").json()["role"] == "caregiver"
    assert client.get("/auth/me").status_code in (401, 403)
    assert client.get("/auth/me", headers={"Authorization": "Bearer nonsense"}).status_code == 401


def test_deactivated_user_is_logged_out_at_once(client, make_user, db):
    acc = make_user("patient")
    db.execute("UPDATE users SET is_active = FALSE WHERE id = %s", (acc.id,))
    assert acc.get("/auth/me").status_code == 401
    r = client.post("/auth/login", json={"identifier": acc.user["email"], "password": PASSWORD})
    assert r.status_code == 403


def test_preferences_saved_on_account(make_user, client):
    acc = make_user("patient")
    r = acc.put("/auth/me/preferences", json={"preferred_language": "ur", "text_scale": 1.3})
    assert r.status_code == 200 and r.json()["preferred_language"] == "ur"
    again = login(client, acc.user["email"])
    assert again.user["preferred_language"] == "ur" and again.user["text_scale"] == 1.3
    assert acc.put("/auth/me/preferences", json={"preferred_language": "fr", "text_scale": 1}).status_code == 422
    assert acc.put("/auth/me/preferences", json={"preferred_language": "en", "text_scale": 5}).status_code == 422


def test_forgot_and_reset_password(client, make_user, db, capsys):
    acc = make_user("patient")
    email = acc.user["email"]
    r = client.post("/auth/forgot-password", json={"email": email})
    assert r.status_code == 200
    # same reply for an unknown email (no account discovery)
    assert client.post("/auth/forgot-password", json={"email": unique_email()}).json() == r.json()
    out = capsys.readouterr().out
    code = out.split("reset your password is: ")[1][:6]
    assert code.isdigit()
    # one code per minute: a second request does not make a new one
    client.post("/auth/forgot-password", json={"email": email})
    assert db.execute("SELECT count(*) c FROM password_resets WHERE user_id=%s", (acc.id,)).fetchone()["c"] == 1

    wrong = "000000" if code != "000000" else "111111"
    bad = client.post("/auth/reset-password", json={"email": email, "code": wrong, "new_password": "newpass123"})
    assert bad.status_code == 400
    ok = client.post("/auth/reset-password", json={"email": email, "code": code, "new_password": "newpass123"})
    assert ok.status_code == 200
    login(client, email, "newpass123")
    # a used code cannot be used again
    again = client.post("/auth/reset-password", json={"email": email, "code": code, "new_password": "other12345"})
    assert again.status_code == 400


def test_reset_code_blocked_after_five_wrong(client, make_user, capsys):
    acc = make_user("patient")
    email = acc.user["email"]
    client.post("/auth/forgot-password", json={"email": email})
    code = capsys.readouterr().out.split("reset your password is: ")[1][:6]
    wrong = "000000" if code != "000000" else "111111"
    for _ in range(5):
        client.post("/auth/reset-password", json={"email": email, "code": wrong, "new_password": "newpass123"})
    r = client.post("/auth/reset-password", json={"email": email, "code": code, "new_password": "newpass123"})
    assert r.status_code == 400


# ---------------- email verification on signup ----------------

def _signup_code(capsys) -> str:
    return capsys.readouterr().out.split("verify your email is: ")[1][:6]


def _register(client, email, phone=None):
    return client.post("/auth/register", json={
        "full_name": "New Person", "email": email, "phone": phone,
        "password": PASSWORD, "role": "patient"})


def test_signup_needs_email_code_before_login(client, capsys):
    email = unique_email()
    capsys.readouterr()
    assert _register(client, email).status_code == 201
    code = _signup_code(capsys)

    # Right password, but not verified yet: no token.
    r = client.post("/auth/login", json={"identifier": email, "password": PASSWORD})
    assert r.status_code == 403
    assert r.json()["detail"] == "Please verify your email first. Enter the code we sent to it"
    # A wrong password still gets the usual 401 (says nothing about verification).
    r = client.post("/auth/login", json={"identifier": email, "password": "wrong-pass"})
    assert r.status_code == 401

    wrong = "000000" if code != "000000" else "111111"
    assert client.post("/auth/verify-email", json={"email": email, "code": wrong}).status_code == 400
    ok = client.post("/auth/verify-email", json={"email": email.upper(), "code": code})
    assert ok.status_code == 200
    acc = login(client, email)
    assert acc.user["email_verified"] is True
    # The code cannot be used twice.
    assert client.post("/auth/verify-email", json={"email": email, "code": code}).status_code == 400


def test_phone_only_signup_needs_no_code(client):
    phone = unique_phone()
    r = client.post("/auth/register", json={
        "full_name": "Phone Only", "phone": phone, "password": PASSWORD, "role": "caregiver"})
    assert r.status_code == 201 and r.json()["email_verified"] is True
    login(client, phone)


def test_signup_code_expires_after_ten_minutes(client, db, capsys):
    email = unique_email()
    capsys.readouterr()
    uid = _register(client, email).json()["id"]
    code = _signup_code(capsys)
    row = db.execute(
        "SELECT expires_at - created_at AS life FROM email_verifications WHERE user_id = %s",
        (uid,)).fetchone()
    assert row["life"].total_seconds() == 600
    db.execute("UPDATE email_verifications SET expires_at = now() - interval '1 second' "
               "WHERE user_id = %s", (uid,))
    assert client.post("/auth/verify-email", json={"email": email, "code": code}).status_code == 400


def test_resend_code(client, db, capsys):
    email = unique_email()
    capsys.readouterr()
    uid = _register(client, email).json()["id"]
    first = _signup_code(capsys)

    # Within a minute: same reply, but no new code.
    r = client.post("/auth/resend-verification", json={"email": email})
    assert r.status_code == 200
    assert "verify your email is" not in capsys.readouterr().out
    # Same reply for an unknown email (no account discovery).
    assert client.post("/auth/resend-verification", json={"email": unique_email()}).json() == r.json()

    # A minute later a new code is sent and the old one stops working.
    db.execute("UPDATE email_verifications SET created_at = created_at - interval '2 minutes' "
               "WHERE user_id = %s", (uid,))
    client.post("/auth/resend-verification", json={"email": email})
    second = _signup_code(capsys)
    if first != second:
        assert client.post("/auth/verify-email", json={"email": email, "code": first}).status_code == 400
    assert client.post("/auth/verify-email", json={"email": email, "code": second}).status_code == 200
    login(client, email)


def test_signup_code_blocked_after_five_wrong(client, capsys):
    email = unique_email()
    capsys.readouterr()
    _register(client, email)
    code = _signup_code(capsys)
    wrong = "000000" if code != "000000" else "111111"
    for _ in range(5):
        client.post("/auth/verify-email", json={"email": email, "code": wrong})
    assert client.post("/auth/verify-email", json={"email": email, "code": code}).status_code == 400


def test_password_reset_also_verifies_email(client, capsys):
    """The reset code also arrives by email, so it proves the address."""
    email = unique_email()
    _register(client, email)
    capsys.readouterr()
    client.post("/auth/forgot-password", json={"email": email})
    code = capsys.readouterr().out.split("reset your password is: ")[1][:6]
    r = client.post("/auth/reset-password",
                    json={"email": email, "code": code, "new_password": "newpass123"})
    assert r.status_code == 200
    login(client, email, "newpass123")


def test_staff_and_walk_ins_need_no_code(make_user):
    """Accounts made by others keep working as before (default TRUE)."""
    for role in ("doctor", "receptionist", "admin"):
        assert make_user(role).user["email_verified"] is True


# ---------------- changing the login email or phone ----------------

def _change_code(capsys) -> str:
    return capsys.readouterr().out.split("confirm this as your new login email is: ")[1][:6]


def test_change_login_email_with_code(client, patient_with_profile, make_user, db, capsys):
    p = patient_with_profile()
    old, new = p.user["email"], unique_email("new")
    assert p.patient["email"] == old          # the profile uses the login email

    # wrong password, own email, taken email
    assert p.post("/auth/me/change-email", json={"new_email": new, "password": "wrong-pass"}).status_code == 400
    assert p.post("/auth/me/change-email", json={"new_email": old.upper(), "password": PASSWORD}).status_code == 400
    other = make_user("patient")
    assert p.post("/auth/me/change-email", json={"new_email": other.user["email"], "password": PASSWORD}).status_code == 409

    capsys.readouterr()
    r = p.post("/auth/me/change-email", json={"new_email": new, "password": PASSWORD})
    assert r.status_code == 200
    out = capsys.readouterr().out
    assert f"To: {new}" in out
    code = out.split("confirm this as your new login email is: ")[1][:6]
    # a second request within a minute is refused
    assert p.post("/auth/me/change-email", json={"new_email": new, "password": PASSWORD}).status_code == 429
    # nothing changes before the code
    assert login(client, old).user["email"] == old

    wrong = "000000" if code != "000000" else "111111"
    assert p.post("/auth/me/confirm-email", json={"code": wrong}).status_code == 400
    ok = p.post("/auth/me/confirm-email", json={"code": code})
    assert ok.status_code == 200 and ok.json()["email"] == new
    out = capsys.readouterr().out
    assert f"To: {old}" in out and "login email was changed" in out

    # log in with the new email only; the profile shows it; the old one is free
    assert login(client, new).id == p.id
    assert client.post("/auth/login", json={"identifier": old, "password": PASSWORD}).status_code == 401
    assert p.get(f"/patients/{p.pid}").json()["profile"]["email"] == new
    assert client.post("/auth/register", json={"full_name": "Someone", "email": old,
                                               "password": PASSWORD, "role": "patient"}).status_code == 201
    activity = p.get(f"/patients/{p.pid}/activity").json()
    assert any(a["description"] == "changed the login email" for a in activity)
    # the code works once
    assert p.post("/auth/me/confirm-email", json={"code": code}).status_code == 400


def test_profile_form_cannot_change_login_email(patient_with_profile, make_user):
    p = patient_with_profile()
    record = p.get(f"/patients/{p.pid}").json()["profile"]
    body = {k: record[k] for k in ("full_name", "date_of_birth", "gender", "blood_group",
                                    "phone", "address")}
    r = p.put(f"/patients/{p.pid}", json={**body, "email": unique_email("other")})
    assert r.status_code == 200 and r.json()["email"] == p.user["email"]


def test_change_email_code_expires_and_others_cannot(patient_with_profile, make_user, db, capsys):
    p = patient_with_profile()
    for role in ("doctor", "receptionist", "admin"):
        assert make_user(role).post("/auth/me/change-email",
                                    json={"new_email": unique_email(), "password": PASSWORD}).status_code == 403
    capsys.readouterr()
    p.post("/auth/me/change-email", json={"new_email": unique_email(), "password": PASSWORD})
    code = _change_code(capsys)
    db.execute("UPDATE email_changes SET expires_at = now() - interval '1 second' WHERE user_id = %s", (p.id,))
    assert p.post("/auth/me/confirm-email", json={"code": code}).status_code == 400


def test_change_login_phone(client, patient_with_profile, make_user):
    p = patient_with_profile()
    phone = unique_phone()
    assert p.post("/auth/me/change-phone", json={"new_phone": phone, "password": "wrong-pass"}).status_code == 400
    r = p.post("/auth/me/change-phone", json={"new_phone": phone, "password": PASSWORD})
    assert r.status_code == 200 and r.json()["phone"] == phone
    assert login(client, phone).id == p.id
    assert p.get(f"/patients/{p.pid}").json()["profile"]["phone"] == phone
    other = make_user("caregiver")
    assert other.post("/auth/me/change-phone", json={"new_phone": phone, "password": PASSWORD}).status_code == 409


def test_admin_sets_login_email(client, make_user, patient_with_profile, capsys):
    admin = make_user("admin")
    p = patient_with_profile()
    cg = make_user("caregiver")
    doc = make_user("doctor")
    new = unique_email("admin-set")
    assert p.post(f"/admin/accounts/{p.id}/email", json={"email": new}).status_code == 403
    assert admin.post(f"/admin/accounts/{doc.id}/email", json={"email": new}).status_code == 404
    assert admin.post(f"/admin/accounts/{cg.id}/email", json={"email": p.user["email"]}).status_code == 409
    capsys.readouterr()
    assert admin.post(f"/admin/accounts/{p.id}/email", json={"email": new}).status_code == 204
    assert f"To: {p.user['email']}" in capsys.readouterr().out
    assert login(client, new).id == p.id
    assert p.get(f"/patients/{p.pid}").json()["profile"]["email"] == new
    assert admin.post(f"/admin/accounts/{cg.id}/email", json={"email": unique_email()}).status_code == 204
