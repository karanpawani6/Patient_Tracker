-- Activity history: record who last changed a patient's profile, like
-- updated_by on conditions, allergies, medications and reports (FR-08).
-- (The activity page reads access_logs through the existing
-- access_logs_patient_idx, so no new index is needed.)
BEGIN;

ALTER TABLE patients
    ADD COLUMN updated_by BIGINT REFERENCES users(id);

COMMIT;
