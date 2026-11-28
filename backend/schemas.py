from datetime import date, datetime
from typing import Annotated, Literal

from pydantic import BaseModel, EmailStr, Field, StringConstraints, field_validator, model_validator

PHONE_PATTERN = r"^\+?[0-9]{11,13}$"


class RegisterRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr | None = None
    phone: str | None = Field(default=None, pattern=PHONE_PATTERN)
    password: str = Field(min_length=8, max_length=128)
    role: Literal["patient", "caregiver"] = "patient"

    @model_validator(mode="after")
    def require_email_or_phone(self):
        if not self.email and not self.phone:
            raise ValueError("Provide an email or a phone number")
        return self


class LoginRequest(BaseModel):
    identifier: str = Field(min_length=3, description="Email or phone number")
    password: str


class UserOut(BaseModel):
    id: int
    full_name: str
    email: str | None
    phone: str | None
    role: str
    preferred_language: str
    text_scale: float
    created_at: datetime


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


# ================= Step 5: patient records (E2) =================

# Text that is trimmed first, so "   " counts as empty (FR-06).
Name = Annotated[str, StringConstraints(strip_whitespace=True, min_length=2, max_length=100)]
ShortText = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]
LongText = Annotated[str, StringConstraints(strip_whitespace=True, max_length=2000)]

Gender = Literal["male", "female", "other"]
BloodGroup = Literal["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-", "unknown"]


class PatientIn(BaseModel):
    """Profile fields a patient, caregiver or admin can submit.
    name, date of birth (age), gender and blood group are required (FR-06)."""

    full_name: Name
    date_of_birth: date
    gender: Gender
    blood_group: BloodGroup
    phone: str | None = Field(default=None, pattern=PHONE_PATTERN)
    email: EmailStr | None = None
    address: LongText | None = None

    @field_validator("date_of_birth")
    @classmethod
    def sensible_birth_date(cls, value: date) -> date:
        if value > date.today():
            raise ValueError("Date of birth cannot be in the future")
        if value.year < 1900:
            raise ValueError("Date of birth is too far in the past")
        return value


class PatientOut(BaseModel):
    id: int
    patient_code: str
    user_id: int | None
    full_name: str
    date_of_birth: date
    age: int
    gender: str
    blood_group: str
    phone: str | None
    email: str | None
    address: str | None
    assigned_doctor_id: int | None
    is_archived: bool
    created_at: datetime
    updated_at: datetime


class ConditionIn(BaseModel):
    condition_name: ShortText
    diagnosed_on: date | None = None
    notes: LongText | None = None


class AllergyIn(BaseModel):
    allergen: ShortText
    reaction: ShortText | None = None
    severity: Literal["mild", "moderate", "severe"] | None = None


class MedicationIn(BaseModel):
    name: ShortText
    dosage: ShortText | None = None
    frequency: ShortText | None = None
    start_date: date | None = None
    end_date: date | None = None

    @model_validator(mode="after")
    def end_after_start(self):
        if self.start_date and self.end_date and self.end_date < self.start_date:
            raise ValueError("End date cannot be before start date")
        return self


class EntryAudit(BaseModel):
    """Who entered an entry and when (FR-08)."""

    id: int
    entered_by: int
    entered_by_name: str
    created_at: datetime
    updated_at: datetime | None


class ConditionOut(ConditionIn, EntryAudit):
    pass


class AllergyOut(AllergyIn, EntryAudit):
    pass


class MedicationOut(MedicationIn, EntryAudit):
    pass


class ReportOut(BaseModel):
    """An uploaded report (FR-07). The file itself is fetched through a
    short-lived link, see routers/reports.py."""

    id: int
    patient_id: int
    title: str
    file_type: Literal["jpg", "png", "pdf"]
    file_size_bytes: int
    uploaded_by: int
    uploaded_by_name: str
    uploaded_at: datetime


class ReportLink(BaseModel):
    url: str
    expires_in_seconds: int


class PatientRecord(BaseModel):
    """The whole record a doctor or patient sees on one screen."""

    profile: PatientOut
    conditions: list[ConditionOut]
    allergies: list[AllergyOut]
    medications: list[MedicationOut]
    reports: list[ReportOut]
