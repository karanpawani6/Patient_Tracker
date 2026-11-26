-- Step 5: conditions, allergies and medications are archived, never deleted (FR-27).
-- updated_by records who last changed an entry, alongside entered_by (FR-08).
BEGIN;

ALTER TABLE medical_conditions
    ADD COLUMN is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN updated_at  TIMESTAMPTZ,
    ADD COLUMN updated_by  BIGINT REFERENCES users(id);

ALTER TABLE allergies
    ADD COLUMN is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN updated_at  TIMESTAMPTZ,
    ADD COLUMN updated_by  BIGINT REFERENCES users(id);

ALTER TABLE medications
    ADD COLUMN is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN updated_at  TIMESTAMPTZ,
    ADD COLUMN updated_by  BIGINT REFERENCES users(id);

-- allergies already has allergies_patient_idx
CREATE INDEX medical_conditions_patient_idx ON medical_conditions (patient_id);
CREATE INDEX medications_patient_idx        ON medications (patient_id);

COMMIT;
