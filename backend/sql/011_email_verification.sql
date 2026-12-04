-- Email verification on signup (added by request, not in the SRS).
-- A patient or caregiver who registers with an email gets a 6-digit code
-- by email and cannot log in until they enter it.
--
-- email_verified is TRUE by default, so every account that already exists,
-- and every account made by someone else (admin's staff, reception's
-- walk-ins, create_admin.py), keeps working. Only /auth/register sets it to
-- FALSE, and only when an email was given (phone-only accounts get no code:
-- there is no SMS service).
BEGIN;

ALTER TABLE users ADD COLUMN email_verified BOOLEAN NOT NULL DEFAULT TRUE;

-- Same shape as password_resets: only the code's hash is stored.
CREATE TABLE email_verifications (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT NOT NULL REFERENCES users(id),
    code_hash  TEXT NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,            -- 10 minutes after sending
    attempts   INT NOT NULL DEFAULT 0,          -- wrong tries; blocked after 5
    used_at    TIMESTAMPTZ,                     -- set when used or replaced
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- A user's newest code, and the one-code-per-minute check.
CREATE INDEX email_verifications_user_idx
    ON email_verifications (user_id, created_at DESC);

COMMIT;
