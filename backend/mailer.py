"""Sending email: "forgot password" codes and appointment reminders.

The SMTP settings come from .env. Gmail works with an app password:

    SMTP_HOST=smtp.gmail.com
    SMTP_PORT=587
    SMTP_USER=yourname@gmail.com
    SMTP_PASSWORD=the 16-letter app password
    SMTP_FROM=Patient Tracker <yourname@gmail.com>

Without SMTP_HOST the email is printed in the server's terminal instead,
so the feature can be tried during development without an email account.
"""

import os
import smtplib
from email.message import EmailMessage

from dotenv import load_dotenv

load_dotenv()


def send_email(to: str, subject: str, body: str) -> None:
    host = os.getenv("SMTP_HOST")
    if not host:
        print(f"\n--- EMAIL (not sent: SMTP_HOST is not set) ---\n"
              f"To: {to}\nSubject: {subject}\n\n{body}\n"
              f"---------------------------------------------\n", flush=True)
        return

    message = EmailMessage()
    message["From"] = os.getenv("SMTP_FROM") or os.environ["SMTP_USER"]
    message["To"] = to
    message["Subject"] = subject
    message.set_content(body)

    # STARTTLS: the connection is encrypted before the password is sent.
    with smtplib.SMTP(host, int(os.getenv("SMTP_PORT", "587")), timeout=20) as smtp:
        smtp.starttls()
        smtp.login(os.environ["SMTP_USER"], os.environ["SMTP_PASSWORD"])
        smtp.send_message(message)
