BEGIN;

-- Blocks UPDATE/DELETE on tables that must never change (FR-15, FR-25)
CREATE FUNCTION forbid_update_delete() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'Rows in % cannot be updated or deleted', TG_TABLE_NAME;
END;
$$;

-- ================= E1: Users and access =================

CREATE TABLE users (
    id                    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name             TEXT NOT NULL,
    email                 TEXT,
    phone                 TEXT UNIQUE,
    password_hash         TEXT NOT NULL,
    role                  TEXT NOT NULL
                          CHECK (role IN ('patient','doctor','caregiver','receptionist','admin')),
    is_active             BOOLEAN NOT NULL DEFAULT TRUE,
    failed_login_attempts INT NOT NULL DEFAULT 0,
    locked_until          TIMESTAMPTZ,
    preferred_language    TEXT NOT NULL DEFAULT 'en' CHECK (preferred_language IN ('en','ur')),
    text_scale            NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (email IS NOT NULL OR phone IS NOT NULL)
);
CREATE UNIQUE INDEX users_email_unique ON users (lower(email));

CREATE TABLE doctors (
    user_id        BIGINT PRIMARY KEY REFERENCES users(id),
    specialization TEXT NOT NULL,
    license_number TEXT NOT NULL UNIQUE
);

-- ================= E2: Patient records =================

CREATE SEQUENCE patient_code_seq START 1;

CREATE TABLE patients (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_code       TEXT NOT NULL UNIQUE
                       DEFAULT ('PT-' || lpad(nextval('patient_code_seq')::text, 6, '0')),
    user_id            BIGINT UNIQUE REFERENCES users(id),
    full_name          TEXT NOT NULL,
    date_of_birth      DATE NOT NULL,
    gender             TEXT NOT NULL CHECK (gender IN ('male','female','other')),
    blood_group        TEXT NOT NULL
                       CHECK (blood_group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-','unknown')),
    phone              TEXT,
    email              TEXT,
    address            TEXT,
    assigned_doctor_id BIGINT REFERENCES doctors(user_id),
    registered_by      BIGINT NOT NULL REFERENCES users(id),
    is_archived        BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX patients_name_idx    ON patients (lower(full_name));
CREATE INDEX patients_phone_idx   ON patients (phone);
CREATE INDEX patients_contact_idx ON patients (lower(email), phone);
CREATE INDEX patients_doctor_idx  ON patients (assigned_doctor_id);

CREATE TABLE caregiver_links (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    caregiver_id BIGINT NOT NULL REFERENCES users(id),
    patient_id   BIGINT NOT NULL REFERENCES patients(id),
    relationship TEXT,
    status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','approved','rejected','removed')),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    responded_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX caregiver_links_active_unique
    ON caregiver_links (caregiver_id, patient_id)
    WHERE status IN ('pending','approved');

CREATE TABLE medical_conditions (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id     BIGINT NOT NULL REFERENCES patients(id),
    condition_name TEXT NOT NULL,
    diagnosed_on   DATE,
    notes          TEXT,
    entered_by     BIGINT NOT NULL REFERENCES users(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE allergies (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id BIGINT NOT NULL REFERENCES patients(id),
    allergen   TEXT NOT NULL,
    reaction   TEXT,
    severity   TEXT CHECK (severity IN ('mild','moderate','severe')),
    entered_by BIGINT NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX allergies_patient_idx ON allergies (patient_id);

CREATE TABLE medications (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id BIGINT NOT NULL REFERENCES patients(id),
    name       TEXT NOT NULL,
    dosage     TEXT,
    frequency  TEXT,
    start_date DATE,
    end_date   DATE,
    entered_by BIGINT NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE reports (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id      BIGINT NOT NULL REFERENCES patients(id),
    title           TEXT NOT NULL,
    file_path       TEXT NOT NULL,
    file_type       TEXT NOT NULL CHECK (file_type IN ('jpg','png','pdf')),
    file_size_bytes INT NOT NULL CHECK (file_size_bytes BETWEEN 1 AND 5242880),
    uploaded_by     BIGINT NOT NULL REFERENCES users(id),
    uploaded_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ================= E4: Appointments =================

CREATE TABLE appointments (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id    BIGINT NOT NULL REFERENCES patients(id),
    doctor_id     BIGINT NOT NULL REFERENCES doctors(user_id),
    start_time    TIMESTAMPTZ NOT NULL,
    end_time      TIMESTAMPTZ NOT NULL,
    status        TEXT NOT NULL DEFAULT 'booked'
                  CHECK (status IN ('booked','cancelled','completed','no_show')),
    reason        TEXT,
    booked_by     BIGINT NOT NULL REFERENCES users(id),
    reminder_sent BOOLEAN NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (end_time > start_time)
);
CREATE UNIQUE INDEX appointments_no_double_booking
    ON appointments (doctor_id, start_time)
    WHERE status <> 'cancelled';

-- ================= E3: Visits and prescriptions =================

CREATE TABLE visits (
    id                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id        BIGINT NOT NULL REFERENCES patients(id),
    doctor_id         BIGINT NOT NULL REFERENCES doctors(user_id),
    appointment_id    BIGINT REFERENCES appointments(id),
    diagnosis         TEXT NOT NULL,
    notes             TEXT,
    corrects_visit_id BIGINT REFERENCES visits(id),
    visit_date        TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX visits_patient_idx ON visits (patient_id, visit_date DESC);
CREATE TRIGGER visits_append_only
    BEFORE UPDATE OR DELETE ON visits
    FOR EACH ROW EXECUTE FUNCTION forbid_update_delete();

CREATE TABLE prescriptions (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    visit_id      BIGINT NOT NULL REFERENCES visits(id),
    medicine_name TEXT NOT NULL,
    dosage        TEXT NOT NULL,
    frequency     TEXT NOT NULL,
    duration_days INT CHECK (duration_days > 0),
    instructions  TEXT
);
CREATE TRIGGER prescriptions_append_only
    BEFORE UPDATE OR DELETE ON prescriptions
    FOR EACH ROW EXECUTE FUNCTION forbid_update_delete();

CREATE TABLE feedback (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    visit_id   BIGINT NOT NULL UNIQUE REFERENCES visits(id),
    patient_id BIGINT NOT NULL REFERENCES patients(id),
    rating     SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ================= E6: Security =================

CREATE TABLE access_logs (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT NOT NULL REFERENCES users(id),
    patient_id BIGINT REFERENCES patients(id),
    action     TEXT NOT NULL,
    details    TEXT,
    ip_address TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX access_logs_user_idx    ON access_logs (user_id, created_at DESC);
CREATE INDEX access_logs_patient_idx ON access_logs (patient_id, created_at DESC);
CREATE TRIGGER access_logs_append_only
    BEFORE UPDATE OR DELETE ON access_logs
    FOR EACH ROW EXECUTE FUNCTION forbid_update_delete();

COMMIT;