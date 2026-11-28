-- Step 6: which of the patient's long-term conditions a visit dealt with.
-- One row links one visit to one condition; a visit can link several.
-- Like visits and prescriptions, rows are never changed or deleted (FR-15).
BEGIN;

CREATE TABLE visit_conditions (
    visit_id     BIGINT NOT NULL REFERENCES visits(id),
    condition_id BIGINT NOT NULL REFERENCES medical_conditions(id),
    PRIMARY KEY (visit_id, condition_id)
);

-- "Which visits dealt with this condition?"
CREATE INDEX visit_conditions_condition_idx ON visit_conditions (condition_id);

CREATE TRIGGER visit_conditions_append_only
    BEFORE UPDATE OR DELETE ON visit_conditions
    FOR EACH ROW EXECUTE FUNCTION forbid_update_delete();

-- Loading a visit's prescriptions.
CREATE INDEX prescriptions_visit_idx ON prescriptions (visit_id);

COMMIT;
