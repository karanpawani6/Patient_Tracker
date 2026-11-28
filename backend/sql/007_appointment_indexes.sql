-- Step 7: indexes for appointments.
-- (Double-booking is already prevented by appointments_no_double_booking
-- from 001_schema.sql, which also serves "a doctor's day" lookups.)
BEGIN;

-- A patient's appointments, newest first.
CREATE INDEX appointments_patient_idx ON appointments (patient_id, start_time DESC);

-- The reminder job (FR-20): booked appointments not yet reminded.
CREATE INDEX appointments_reminder_idx ON appointments (start_time)
    WHERE status = 'booked' AND NOT reminder_sent;

COMMIT;
