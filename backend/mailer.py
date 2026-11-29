"""Sending email: "forgot password" codes and appointment reminders.

Three ways, chosen by what is set in .env (or the host's environment):

1. BREVO_API_KEY set: sent through Brevo's web API over HTTPS. Used on the
   deployed server, because free hosting (Render) blocks the SMTP ports.
   The sender address in SMTP_FROM must be verified in Brevo.

2. SMTP_HOST set: sent through an SMTP server. Gmail works with an app
   password (used on the laptop):

    SMTP_HOST=smtp.gmail.com
    SMTP_PORT=587
    SMTP_USER=yourname@gmail.com
    SMTP_PASSWORD=the 16-letter app password
    SMTP_FROM=Patient Tracker <yourname@gmail.com>

3. Neither: the email is printed in the server's terminal instead, so the
   feature can be tried without an email account (and the tests use this).
"""

import os
import smtplib
from email.message import EmailMessage
from email.utils import parseaddr

import httpx
from dotenv import load_dotenv

load_dotenv()

BREVO_URL = "https://api.brevo.com/v3/smtp/email"


def send_email(to: str, subject: str, body: str) -> None:
    sender = os.getenv("SMTP_FROM") or os.getenv("SMTP_USER") or ""

    if os.getenv("BREVO_API_KEY"):
        _send_with_brevo(sender, to, subject, body)
        return

    host = os.getenv("SMTP_HOST")
    if not host:
        print(f"\n--- EMAIL (not sent: SMTP_HOST is not set) ---\n"
              f"To: {to}\nSubject: {subject}\n\n{body}\n"
              f"---------------------------------------------\n", flush=True)
        return

    message = EmailMessage()
    message["From"] = sender or os.environ["SMTP_USER"]
    message["To"] = to
    message["Subject"] = subject
    message.set_content(body)

    # STARTTLS: the connection is encrypted before the password is sent.
    with smtplib.SMTP(host, int(os.getenv("SMTP_PORT", "587")), timeout=20) as smtp:
        smtp.starttls()
        smtp.login(os.environ["SMTP_USER"], os.environ["SMTP_PASSWORD"])
        smtp.send_message(message)


def _send_with_brevo(sender: str, to: str, subject: str, body: str) -> None:
    """One HTTPS request; raises if Brevo refuses, like smtplib would."""
    name, address = parseaddr(sender)
    response = httpx.post(
        BREVO_URL,
        headers={"api-key": os.environ["BREVO_API_KEY"], "accept": "application/json"},
        json={
            "sender": {"name": name or "Patient Tracker", "email": address},
            "to": [{"email": to}],
            "subject": subject,
            "textContent": body,
        },
        timeout=20,
    )
    response.raise_for_status()
