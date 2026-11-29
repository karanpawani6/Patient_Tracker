"""Registration, login, lock, session, preferences, forgot password (FR-01..03)."""

from conftest import PASSWORD, login, unique_email, unique_phone


def test_register_and_login_with_email_and_phone(client):
    email, phone = unique_email(), unique_phone()
    r = client.post("/auth/register", json={
        "full_name": "Sara", "email": email, "phone": phone,
        "password": PASSWORD, "role": "patient"})
    assert r.status_code == 201
    assert "password_hash" not in r.json()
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
