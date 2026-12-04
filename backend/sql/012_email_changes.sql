-- Changing the login email (added by request, not in the SRS).
-- A patient or caregiver asks for a new login email; a 6-digit code goes
-- to the NEW address, and the change happens only when it is entered.
-- Same shape as email_verifications: only the code's hash is stored.
BEGIN;

CREATE TABLE email_changes (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT NOT NULL REFERENCES users(id),
    new_email  TEXT NOT NULL,
    code_hash  TEXT NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,            -- 10 minutes after sending
    attempts   INT NOT NULL DEFAULT 0,          -- wrong tries; blocked after 5
    used_at    TIMESTAMPTZ,                     -- set when used or replaced
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX email_changes_user_idx ON email_changes (user_id, created_at DESC);

-- From now on a patient with an account has one email: the login email
-- is also the profile's email. Bring existing profiles in line once.
UPDATE patients p
SET email = u.email
FROM users u
WHERE u.id = p.user_id
  AND u.email IS NOT NULL
  AND p.email IS DISTINCT FROM u.email;

COMMIT;
