-- Step 5C: uploaded reports are archived, never deleted (FR-27).
-- The file stays on disk and the row stays in the table; it is only hidden.
BEGIN;

ALTER TABLE reports
    ADD COLUMN is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN updated_at  TIMESTAMPTZ,
    ADD COLUMN updated_by  BIGINT REFERENCES users(id);

CREATE INDEX reports_patient_idx ON reports (patient_id);

COMMIT;
