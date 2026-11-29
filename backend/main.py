import os
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from db import DBSession, pool
from reminders import ReminderThread
from routers import (
    activity, admin, appointments, auth, caregivers, feedback, patients, reception,
    reports, visits,
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    pool.open(wait=True, timeout=10)
    # FR-20: email reminders 24 hours before appointments (reminders.py).
    reminder_thread = ReminderThread()
    reminder_thread.start()
    yield
    reminder_thread.stop()
    pool.close()


app = FastAPI(title="Patient Tracker API", lifespan=lifespan)

# Which websites may call this API from a browser: the app on this computer
# (any port), plus the deployed website from CORS_ORIGINS, e.g.
# CORS_ORIGINS=https://karanpawani6.github.io (comma-separated if several).
# The Android app is not a browser, so CORS does not apply to it.
app.add_middleware(
    CORSMiddleware,
    allow_origins=[o.strip() for o in os.getenv("CORS_ORIGINS", "").split(",") if o.strip()],
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(patients.router)
app.include_router(reports.router)
app.include_router(caregivers.router)
app.include_router(activity.router)
app.include_router(reception.router)
app.include_router(visits.router)
app.include_router(appointments.router)
app.include_router(feedback.router)
app.include_router(admin.router)


@app.get("/")
def home():
    return {"message": "Patient Tracker backend is running"}


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.get("/db-check")
def db_check(conn: DBSession):
    info = conn.execute("SELECT now() AS server_time").fetchone()
    tables = conn.execute(
        """
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
        ORDER BY table_name
        """
    ).fetchall()
    return {
        "database": "connected",
        "server_time": info["server_time"],
        "tables": [row["table_name"] for row in tables],
    }