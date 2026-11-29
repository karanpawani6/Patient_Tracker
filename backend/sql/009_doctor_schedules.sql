-- Step 8D: patients choose their doctor; each doctor has working hours and
-- can be on leave.
BEGIN;

-- A doctor's working hours on one day of the week (one block per day).
-- weekday: 0 = Monday ... 6 = Sunday (Python's date.weekday()).
CREATE TABLE doctor_schedules (
    doctor_id  BIGINT NOT NULL REFERENCES doctors(user_id),
    weekday    SMALLINT NOT NULL CHECK (weekday BETWEEN 0 AND 6),
    start_time TIME NOT NULL,
    end_time   TIME NOT NULL,
    CHECK (end_time > start_time),
    PRIMARY KEY (doctor_id, weekday)
);

-- Existing doctors keep the hours every doctor had until now:
-- Monday to Saturday, 09:00 to 17:00.
INSERT INTO doctor_schedules (doctor_id, weekday, start_time, end_time)
SELECT d.user_id, day, '09:00', '17:00'
FROM doctors d CROSS JOIN generate_series(0, 5) AS day;

-- Days a doctor is unavailable (sick, holiday). Never deleted: removing a
-- leave archives it (FR-27).
CREATE TABLE doctor_leaves (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_id   BIGINT NOT NULL REFERENCES doctors(user_id),
    start_date  DATE NOT NULL,
    end_date    DATE NOT NULL,
    reason      TEXT,
    created_by  BIGINT NOT NULL REFERENCES users(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (end_date >= start_date)
);
CREATE INDEX doctor_leaves_doctor_idx ON doctor_leaves (doctor_id, end_date)
    WHERE NOT is_archived;

-- A doctor's access to a patient now comes from appointments (a booked or
-- completed appointment with that patient), not from an assignment.
CREATE INDEX appointments_doctor_patient_idx ON appointments (doctor_id, patient_id)
    WHERE status <> 'cancelled';

COMMENT ON COLUMN patients.assigned_doctor_id IS
    'Not used since Step 8D: patients choose a doctor when booking.';

COMMIT;
