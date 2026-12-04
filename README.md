# Patient Tracker

A healthcare record system that keeps each patient's information and medical
history in one place, so a doctor can see the complete record at any time.
One Flutter codebase gives an **Android app** and a **website**, both backed
by one **FastAPI** server and a **PostgreSQL** database.

CSE312 Software Engineering, Fall 2026, IBA Karachi (Team Alpha).
Requirements: [`SE-M1.pdf`](SE-M1.pdf) (22 user stories, 27 functional and
14 non-functional requirements).

## Try it

| | |
|---|---|
| Website | https://karanpawani6.github.io/Patient_Tracker/ |
| Android app | [Download PatientTracker.apk](https://github.com/karanpawani6/Patient_Tracker/releases/latest/download/PatientTracker.apk) (Android 8.0+) |
| API | https://patient-tracker-api-p1gu.onrender.com (docs at `/docs`) |

The server runs on a free plan: after a quiet period the first request can
take 30 to 60 seconds while it wakes up. Emails (password reset codes and
reminders) may land in the Spam folder at first.

## Screenshots

<p>
  <img src="docs/screenshots/login.png" width="200" alt="Login">
  <img src="docs/screenshots/patient_0_records.png" width="200" alt="Patient record overview">
  <img src="docs/screenshots/patient_3_appointments.png" width="200" alt="Appointments">
  <img src="docs/screenshots/patient_0_records_ur.png" width="200" alt="Record in Urdu">
</p>
<p>
  <img src="docs/screenshots/doctor_0_today.png" width="200" alt="Doctor's day">
  <img src="docs/screenshots/admin_4_logs.png" width="200" alt="Access log">
  <img src="docs/screenshots/wide_patient_records.png" width="420" alt="Website on a laptop">
</p>

(Screenshots use made-up sample data.)

## What each role can do

Every role can use both the app and the website; the screens change with
the role after login, and the layout adapts to the screen width.

| Role | Main features |
|---|---|
| Patient | Register and log in; profile, conditions, allergies, medicines; upload reports (JPG, PNG, PDF up to 5 MB); choose a doctor and book or cancel appointments; visit history (read-only); rate a visit once; approve caregivers; see who changed the record |
| Caregiver | Request access with a patient ID; once approved, view and update that patient's record and appointments |
| Doctor | Today's appointments in time order; search own patients; full history newest first; add visits with diagnosis, notes and prescriptions; corrections as new entries; warning when a prescribed medicine matches an allergy |
| Receptionist | Register walk-in patients with a duplicate warning; search patients; book appointments for them |
| Admin | Create, edit and deactivate doctors and receptionists; working hours and leave; move or cancel affected appointments; archive and restore patient records; reset passwords; ratings per doctor; access log with filters |

Also: English and Urdu with right-to-left layout, adjustable text size,
automatic logout after 15 minutes of inactivity, account lock after five
wrong passwords, and appointment reminders 24 hours and 2 hours before (phone
notification, in-app banner and email).

## How it is built

```mermaid
flowchart LR
  A[Android app] -->|HTTPS, JSON, JWT| API
  W[Website] -->|HTTPS, JSON, JWT| API
  API[FastAPI server] -->|raw SQL, psycopg| DB[(PostgreSQL)]
  API -->|email| M[Brevo / SMTP]
```

| Part | Technology |
|---|---|
| App and website | Flutter (Dart): `provider`, `go_router`, `dio`, `flutter_secure_storage`, `flutter_local_notifications` |
| Server | FastAPI (Python 3.14), psycopg 3 with a connection pool, **raw SQL, no ORM** |
| Database | PostgreSQL 18; schema in numbered SQL files (`backend/sql/001` to `010`) |
| Security | Argon2 password hashes, JWT login tokens, role checks on every endpoint, every record access logged |
| Hosting | Render (server), Neon (database), GitHub Pages (website), Brevo (email) |

Key rules the code enforces:

- **Who may see a record (NFR-03):** the patient, a doctor the patient has
  booked, an approved caregiver, or an admin. Checked in one place,
  `backend/access.py`, which also writes the access log (FR-25).
- **Nothing is deleted (FR-27):** entries, reports and whole records are
  archived. Visits, prescriptions and the access log are append-only; the
  database itself rejects changes to them.
- **No double booking:** a unique index on doctor and start time.

## Project layout

```
backend/            FastAPI server
  routers/          one file per feature (auth, patients, reports, visits, ...)
  sql/              database schema, run in order
  tests/            pytest suite (uses a separate test database)
  access.py         record visibility rule and access logging
  reminders.py      background thread for reminder emails
frontend/           Flutter app and website
  lib/screens/      screens by role and feature
  lib/l10n/         English and Urdu text
  lib/theme.dart    colours, cards and fonts
  test/             widget and unit tests
render.yaml         how Render builds and starts the server
```

## Run it locally

Needs Python 3.14, Flutter and PostgreSQL.

**Database:** create a database and run the files in `backend/sql/` in
order (or `python setup_database.py`).

**Server** (from `backend/`):

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
copy .env.example .env        # then fill in DATABASE_URL and JWT_SECRET
python create_admin.py        # the first admin account
python -m fastapi dev main.py
```

API docs: http://127.0.0.1:8000/docs

**App** (from `frontend/`):

```powershell
flutter pub get
flutter run -d chrome
```

For a phone on the same Wi-Fi, build with the laptop's address:
`flutter build apk --release --dart-define=API_URL=http://<laptop-ip>:8000`
(and start the server with `--host 0.0.0.0`).

## Tests

```powershell
cd backend;  python -m pytest     # API tests on a throwaway database
cd frontend; flutter test         # widget and unit tests
```

## Deployment

- **Server:** Render reads `render.yaml` (free plan, Singapore). Secrets
  (`DATABASE_URL`, `BREVO_API_KEY`, `SMTP_FROM`) are set in Render's
  dashboard, never in the repository.
- **Database:** Neon; tables created with `python setup_database.py`.
- **Website:** `flutter build web --release --base-href /Patient_Tracker/
  --dart-define=API_URL=<server address>`, published on the `gh-pages`
  branch.
- **Android:** `flutter build apk --release --split-per-abi
  --dart-define=API_URL=<server address>`.
