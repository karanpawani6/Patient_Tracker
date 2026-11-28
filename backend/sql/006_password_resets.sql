-- Step 6b: one-time codes for "forgot password".
-- Already run. This file was found empty after it had been run; its
-- content was rebuilt on 2026-11-29 from the table in the database, so a
-- new database (e.g. at deployment) gets the same table.
-- The code itself is never stored, only its hash (like passwords).
BEGIN;

CREATE TABLE password_resets (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT NOT NULL REFERENCES users(id),
    code_hash  TEXT NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    attempts   INT NOT NULL DEFAULT 0,      -- wrong tries; blocked after 5
    used_at    TIMESTAMPTZ,                 -- set when used or replaced
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- A user's newest code, and the one-code-per-minute check.
CREATE INDEX password_resets_user_idx ON password_resets (user_id, created_at DESC);

COMMIT;
