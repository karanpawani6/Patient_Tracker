"""Uploaded reports, E2 (FR-07, FR-08, FR-25, FR-27).

    POST   /patients/{id}/reports              upload a JPG, PNG or PDF (max 5 MB)
    POST   /patients/{id}/reports/{rid}/link   get a short-lived link to open it
    GET    /reports/file?token=...             the file itself (opened by the link)
    DELETE /patients/{id}/reports/{rid}        archive (never a real delete)

The list of reports comes back inside the patient record
(GET /patients/{id}), so there is no separate list endpoint.

Files are stored in the database (table report_files, migration 010), so
they survive on hosting whose disk is wiped on restart. Reports uploaded
before that are still read from backend/uploads/ (reports.file_path).
"""

import re
from pathlib import Path
from typing import Annotated

import jwt
from fastapi import APIRouter, Depends, Form, HTTPException, Request, UploadFile, status
from fastapi.responses import FileResponse, Response

from access import log_access, open_patient_record, refuse_doctor
from db import DB, DBSession
from deps import get_current_user
from schemas import ReportLink, ReportOut
from security import REPORT_LINK_MINUTES, create_report_token, decode_report_token

router = APIRouter(tags=["Reports"])

UPLOAD_DIR = Path(__file__).resolve().parent.parent / "uploads"
MAX_BYTES = 5 * 1024 * 1024  # FR-07: 5 MB

MEDIA_TYPES = {"jpg": "image/jpeg", "png": "image/png", "pdf": "application/pdf"}

REPORT_SELECT = """
    SELECT r.*, u.full_name AS uploaded_by_name
    FROM reports r
    JOIN users u ON u.id = r.uploaded_by
"""


# ---------------- helpers ----------------

def detect_file_type(data: bytes) -> str | None:
    """Decide the type from the file's first bytes ("magic number"), not
    from its name. Renaming virus.exe to virus.pdf does not fool this."""
    if data.startswith(b"\xff\xd8\xff"):
        return "jpg"
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "png"
    if data.startswith(b"%PDF-"):
        return "pdf"
    return None


def load_reports(conn: DB, patient_id: int) -> list[dict]:
    """Active reports of a patient, newest first. Used by build_record."""
    return conn.execute(
        REPORT_SELECT
        + " WHERE r.patient_id = %s AND NOT r.is_archived ORDER BY r.uploaded_at DESC",
        (patient_id,),
    ).fetchall()


def load_report(conn: DB, patient_id: int, report_id: int) -> dict:
    report = conn.execute(
        REPORT_SELECT
        + " WHERE r.id = %s AND r.patient_id = %s AND NOT r.is_archived",
        (report_id, patient_id),
    ).fetchone()
    if report is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Report not found")
    return report


# ---------------- endpoints ----------------

@router.post(
    "/patients/{patient_id}/reports",
    response_model=ReportOut,
    status_code=status.HTTP_201_CREATED,
)
def upload_report(
    conn: DBSession,
    patient_id: int,
    request: Request,
    title: Annotated[str, Form(max_length=200)],
    file: UploadFile,
    user: dict = Depends(get_current_user),
):
    """FR-07: a JPG, PNG or PDF of at most 5 MB. FR-08: uploaded_by records
    who sent it (the patient, a caregiver, ...)."""
    open_patient_record(conn, user, patient_id, "upload_report", request, log=False)

    title = title.strip()
    if not title:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "Enter a title for the report")

    # Read one byte more than the limit: if we get it, the file is too big.
    data = file.file.read(MAX_BYTES + 1)
    if len(data) == 0:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_CONTENT, "The file is empty")
    if len(data) > MAX_BYTES:
        raise HTTPException(
            status.HTTP_413_CONTENT_TOO_LARGE, "The file is larger than 5 MB"
        )
    file_type = detect_file_type(data)
    if file_type is None:
        raise HTTPException(
            status.HTTP_415_UNSUPPORTED_MEDIA_TYPE, "Only JPG, PNG and PDF files are allowed"
        )

    new_id = conn.execute(
        """
        INSERT INTO reports (patient_id, title, file_type, file_size_bytes,
                             uploaded_by)
        VALUES (%s, %s, %s, %s, %s)
        RETURNING id
        """,
        (patient_id, title, file_type, len(data), user["id"]),
    ).fetchone()["id"]
    # Same transaction: either both rows are saved or neither is.
    conn.execute(
        "INSERT INTO report_files (report_id, data) VALUES (%s, %s)",
        (new_id, data),
    )

    log_access(conn, user["id"], patient_id, "upload_report", request, title)
    return load_report(conn, patient_id, new_id)


@router.post("/patients/{patient_id}/reports/{report_id}/link", response_model=ReportLink)
def get_report_link(
    conn: DBSession,
    patient_id: int,
    report_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """Access is checked and logged here (NFR-03, FR-25). The link it
    returns works for REPORT_LINK_MINUTES and only for this one report."""
    open_patient_record(
        conn, user, patient_id, "view_report", request, f"report {report_id}", log=False
    )
    report = load_report(conn, patient_id, report_id)  # 404 if missing
    log_access(conn, user["id"], patient_id, "view_report", request, report["title"])
    token = create_report_token(report_id, user["id"])
    url = str(request.url_for("open_report_file").include_query_params(token=token))
    return {"url": url, "expires_in_seconds": REPORT_LINK_MINUTES * 60}


@router.get("/reports/file", name="open_report_file")
def open_report_file(conn: DBSession, token: str):
    """Opened by the browser from the link above, so no Authorization
    header; the token in the URL is the permission."""
    try:
        report_id = int(decode_report_token(token)["rid"])
    except (jwt.PyJWTError, KeyError, ValueError):
        raise HTTPException(
            status.HTTP_401_UNAUTHORIZED, "This link is invalid or has expired"
        )

    report = conn.execute(
        """
        SELECT r.title, r.file_type, r.file_path, f.data
        FROM reports r
        LEFT JOIN report_files f ON f.report_id = r.id
        WHERE r.id = %s AND NOT r.is_archived
        """,
        (report_id,),
    ).fetchone()
    if report is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Report not found")

    # Keep the download name to safe characters so it cannot break the header.
    safe_title = re.sub(r"[^\w\- ]", "_", report["title"])[:100]
    filename = f"{safe_title}.{report['file_type']}"
    media_type = MEDIA_TYPES[report["file_type"]]

    if report["data"] is not None:
        return Response(
            content=bytes(report["data"]),
            media_type=media_type,
            # inline: show it in the browser instead of downloading it.
            headers={"Content-Disposition": f'inline; filename="{filename}"'},
        )

    # A report uploaded before migration 010: the file is on disk.
    path = UPLOAD_DIR / report["file_path"] if report["file_path"] else None
    if path is None or not path.is_file():
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Report not found")
    return FileResponse(
        path,
        media_type=media_type,
        filename=filename,
        content_disposition_type="inline",
    )


@router.delete(
    "/patients/{patient_id}/reports/{report_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def archive_report(
    conn: DBSession,
    patient_id: int,
    report_id: int,
    request: Request,
    user: dict = Depends(get_current_user),
):
    """FR-27: the row and the file stay; the report is only hidden."""
    open_patient_record(
        conn, user, patient_id, "archive_report", request, f"report {report_id}", log=False
    )
    refuse_doctor(conn, user, patient_id, "archive_report", request,
                  "Doctors can upload reports but not remove them")
    report = load_report(conn, patient_id, report_id)  # 404 if missing
    conn.execute(
        "UPDATE reports SET is_archived = TRUE, updated_at = now(), updated_by = %s "
        "WHERE id = %s",
        (user["id"], report_id),
    )
    log_access(conn, user["id"], patient_id, "archive_report", request, report["title"])
