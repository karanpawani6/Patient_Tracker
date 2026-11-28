-- Step 7C: a second reminder 2 hours before the appointment (FR-20).
-- reminder_sent (001_schema.sql) records the 24-hour reminder;
-- reminder_2h_sent records the 2-hour one.
BEGIN;

ALTER TABLE appointments
    ADD COLUMN reminder_2h_sent BOOLEAN NOT NULL DEFAULT FALSE;

-- The reminder job: booked appointments still waiting for the 2-hour reminder.
CREATE INDEX appointments_reminder_2h_idx ON appointments (start_time)
    WHERE status = 'booked' AND NOT reminder_2h_sent;

COMMIT;
