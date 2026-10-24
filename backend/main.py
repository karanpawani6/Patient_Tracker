from fastapi import FastAPI

app = FastAPI(title="Patient Tracker API")


@app.get("/")
def home():
    return {"message": "Patient Tracker backend is running"}


@app.get("/health")
def health_check():
    return {"status": "ok"}