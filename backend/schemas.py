from datetime import date, datetime, time
from typing import Annotated, Literal

from pydantic import BaseModel, BeforeValidator, EmailStr, Field, StringConstraints, field_validator, model_validator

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


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    email: EmailStr
    code: str = Field(pattern=r"^[0-9]{6}$")
    new_password: str = Field(min_length=8, max_length=128)  # same rule as FR-01


class VerifyEmailRequest(BaseModel):
    """The 6-digit code emailed at signup."""

    email: EmailStr
    code: str = Field(pattern=r"^[0-9]{6}$")


class ResendVerificationRequest(BaseModel):
    email: EmailStr


class ChangeEmailRequest(BaseModel):
    """Step 1 of changing the login email: the current password proves it
    is the account's owner; the code goes to new_email."""

    new_email: EmailStr
    password: str


class ConfirmEmailChange(BaseModel):
    code: str = Field(pattern=r"^[0-9]{6}$")


class ChangePhoneRequest(BaseModel):
    new_phone: str = Field(pattern=PHONE_PATTERN)
    password: str


class AdminSetEmail(BaseModel):
    email: EmailStr


class CaregiverUpdate(BaseModel):
    """What an admin can correct on a caregiver account. The login email
    has its own endpoint (/admin/accounts/{id}/email), like the password."""

    full_name: str = Field(min_length=2, max_length=100)
    phone: str | None = Field(default=None, pattern=PHONE_PATTERN)


class UserOut(BaseModel):
    id: int
    full_name: str
    email: str | None
    phone: str | None
    role: str
    preferred_language: str
    text_scale: float
    created_at: datetime
    # False only right after signing up with an email, until the code is
    # entered. Queries that do not select it are for verified accounts.
    email_verified: bool = True


class PreferencesIn(BaseModel):
    """The user's own display settings (NFR-13, NFR-14): the app's
    language and text size (1.0 = normal)."""

    preferred_language: Literal["en", "ur"]
    text_scale: float = Field(ge=0.8, le=1.6)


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
    is_archived: bool
    created_at: datetime
    updated_at: datetime
    registered_by_name: str
    # Who last changed the profile; None if never changed since 004.
    updated_by_name: str | None = None
    # The patient's login email, if they have one. The profile's email is
    # this one and is changed only through /auth/me/change-email or an admin.
    account_email: str | None = None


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
    # Who last edited it; None if never edited.
    updated_by_name: str | None = None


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


# ---------------- caregiver links (FR-04) ----------------

# "pt-000005 " is accepted as "PT-000005". BeforeValidator runs first;
# StringConstraints(to_upper=True) would run after the pattern check.
PatientCode = Annotated[
    str,
    BeforeValidator(lambda v: v.strip().upper() if isinstance(v, str) else v),
    StringConstraints(pattern=r"^PT-[0-9]{6,}$"),
]


class CaregiverLinkRequest(BaseModel):
    """A caregiver asks to manage a patient, identified by the patient ID
    the patient gave them, e.g. "PT-000005"."""

    patient_code: PatientCode
    relationship: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=50)
    ] | None = None


class CaregiverLinkUpdate(BaseModel):
    """The new status. Which changes are allowed depends on who asks; see
    ALLOWED_CHANGES in routers/caregivers.py."""

    status: Literal["approved", "rejected", "removed"]


class CaregiverLinkOut(BaseModel):
    id: int
    status: Literal["pending", "approved", "rejected", "removed"]
    relationship: str | None
    requested_at: datetime
    responded_at: datetime | None
    patient_id: int
    patient_code: str
    # Hidden from the caregiver until the patient approves (privacy).
    patient_name: str | None
    caregiver_id: int
    caregiver_name: str
    caregiver_email: str | None
    caregiver_phone: str | None


# ---------------- activity history ----------------

class ActivityOut(BaseModel):
    """One line of a patient's activity history, from access_logs."""

    id: int
    action: str  # the code, e.g. "edit_allergies"
    kind: Literal["add", "edit", "archive", "upload", "create", "update",
                  "access", "view", "denied", "admin", "other"]
    description: str  # e.g. "edited an allergy"
    details: str | None  # e.g. "Peanuts: severity: mild → severe"
    user_name: str
    user_role: str
    created_at: datetime


# ---------------- reception: walk-ins and patient search ----------------

class WalkInIn(PatientIn):
    """A receptionist registers a patient without a smartphone (US-12).
    confirm_duplicate=True: register even though matches were found (FR-10)."""

    confirm_duplicate: bool = False


class PatientSummary(BaseModel):
    """Who the patient is, without any medical data: what a receptionist
    may see (NFR-03)."""

    id: int
    patient_code: str
    full_name: str
    date_of_birth: date
    age: int
    gender: str
    phone: str | None
    email: str | None
    blood_group: str
    address: str | None
    has_account: bool  # False for walk-ins without the app
    registered_by: int
    registered_by_name: str
    created_at: datetime
    # Only in a duplicate warning: why this patient looks like the new one.
    match_reasons: list[str] = []


# ---------------- visits and prescriptions (Step 6, E3) ----------------

class PrescriptionIn(BaseModel):
    medicine_name: ShortText
    dosage: ShortText  # e.g. "500 mg"
    frequency: ShortText  # e.g. "twice a day"
    duration_days: int | None = Field(default=None, gt=0, le=3650)
    instructions: LongText | None = None  # e.g. "after meals"


class VisitIn(BaseModel):
    """FR-14: what the doctor writes after a checkup. The date and the
    doctor are not sent; the server records them."""

    diagnosis: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=2000)
    ]
    notes: LongText | None = None
    prescriptions: list[PrescriptionIn] = Field(default=[], max_length=30)
    # The patient's long-term conditions this visit dealt with.
    condition_ids: list[int] = Field(default=[], max_length=50)
    # FR-15: set when this visit corrects an earlier one.
    corrects_visit_id: int | None = None
    # FR-16: true once the doctor has seen the allergy warning and goes ahead.
    acknowledge_allergy_warning: bool = False


class OpenAppointmentOut(BaseModel):
    """Today's booking a new visit would complete, or nulls if none."""

    appointment_id: int | None
    start_time: datetime | None


class PrescriptionOut(PrescriptionIn):
    id: int


class LinkedCondition(BaseModel):
    id: int
    condition_name: str


class VisitOut(BaseModel):
    id: int
    patient_id: int
    visit_date: datetime
    doctor_id: int
    doctor_name: str
    doctor_specialization: str
    diagnosis: str
    notes: str | None
    prescriptions: list[PrescriptionOut]
    conditions: list[LinkedCondition]
    corrects_visit_id: int | None
    # Later visits that correct this one, so the app can say "corrected".
    corrected_by_visit_ids: list[int]
    # FR-21: the patient's rating of this visit. Sent to the patient,
    # caregivers and admins; None for doctors, so patients can rate freely.
    feedback: "VisitFeedback | None" = None


class AllergyWarning(BaseModel):
    medicine_name: str
    allergen: str
    severity: str | None
    reaction: str | None


# ---------------- appointments (Step 7, E4) ----------------

class AppointmentIn(BaseModel):
    """FR-18: the patient (or whoever books for them) chooses the doctor
    (Step 8D). The length is one slot, so only the start time is sent."""

    doctor_id: int
    start_time: datetime
    reason: Annotated[
        str, StringConstraints(strip_whitespace=True, max_length=500)
    ] | None = None


class AppointmentOut(BaseModel):
    id: int
    patient_id: int
    patient_code: str
    patient_name: str
    doctor_id: int
    doctor_name: str
    start_time: datetime
    end_time: datetime
    status: Literal["booked", "cancelled", "completed", "no_show"]
    reason: str | None
    booked_by_name: str
    created_at: datetime


class SlotsOut(BaseModel):
    """Free slots of one doctor on one day."""

    doctor_id: int
    doctor_name: str
    day: date
    slot_minutes: int
    # The doctor's hours that day; None on a day off.
    start_time: time | None
    end_time: time | None
    on_leave: bool
    free: list[datetime]


class WorkingHours(BaseModel):
    """A doctor's hours on one day of the week (0 = Monday ... 6 = Sunday)."""

    weekday: int = Field(ge=0, le=6)
    start_time: time
    end_time: time

    @model_validator(mode="after")
    def end_after_start(self):
        if self.end_time <= self.start_time:
            raise ValueError("The end time must be after the start time")
        return self


class LeaveOut(BaseModel):
    id: int
    start_date: date
    end_date: date
    reason: str | None


class LeaveIn(BaseModel):
    start_date: date
    end_date: date
    reason: Annotated[
        str, StringConstraints(strip_whitespace=True, max_length=200)
    ] | None = None

    @model_validator(mode="after")
    def end_not_before_start(self):
        if self.end_date < self.start_date:
            raise ValueError("The last day cannot be before the first day")
        return self


class LeaveDates(BaseModel):
    start_date: date
    end_date: date


class DoctorPublic(BaseModel):
    """A doctor as patients see them (Step 8D): no email or phone."""

    id: int
    full_name: str
    specialization: str
    license_number: str
    hours: list[WorkingHours]
    # Leave that has not ended yet (dates only, the reason is private).
    upcoming_leaves: list[LeaveDates] = []


# ---------------- feedback (Step 7, FR-21, FR-22) ----------------

class FeedbackIn(BaseModel):
    """FR-21: 1 to 5 stars and an optional comment."""

    rating: int = Field(ge=1, le=5)
    comment: LongText | None = None


class VisitFeedback(BaseModel):
    """The patient's own rating, shown on their visit history."""

    rating: int
    comment: str | None
    created_at: datetime


class FeedbackOut(BaseModel):
    """One rating, as the admin sees it (FR-22)."""

    id: int
    rating: int
    comment: str | None
    created_at: datetime
    visit_id: int
    visit_date: datetime
    doctor_id: int
    doctor_name: str
    patient_id: int
    patient_code: str
    patient_name: str


class DoctorRating(BaseModel):
    """FR-22: the average rating of one doctor. average is None when the
    doctor has no ratings yet."""

    doctor_id: int
    doctor_name: str
    specialization: str
    is_active: bool
    ratings: int
    average: float | None


class FeedbackOverview(BaseModel):
    doctors: list[DoctorRating]
    feedback: list[FeedbackOut]


VisitOut.model_rebuild()


# ---------------- administration (Step 8, FR-23) ----------------

class StaffBase(BaseModel):
    full_name: Name
    email: EmailStr | None = None
    phone: str | None = Field(default=None, pattern=PHONE_PATTERN)
    # Doctors only (the doctors table); ignored for receptionists.
    specialization: ShortText | None = None
    license_number: ShortText | None = None

    @model_validator(mode="after")
    def require_email_or_phone(self):
        if not self.email and not self.phone:
            raise ValueError("Provide an email or a phone number")
        return self


class StaffCreate(StaffBase):
    """FR-23: only doctors and receptionists are created here. Admins are
    created with create_admin.py, patients and caregivers register."""

    role: Literal["doctor", "receptionist"]
    password: str = Field(min_length=8, max_length=128)  # same rule as FR-01

    @model_validator(mode="after")
    def doctor_details(self):
        if self.role == "doctor" and not (self.specialization and self.license_number):
            raise ValueError("A doctor needs a specialization and a licence number")
        return self


class StaffUpdate(StaffBase):
    """The role and the password are not changed here (the password has its
    own endpoint)."""


class NewPassword(BaseModel):
    new_password: str = Field(min_length=8, max_length=128)


class StaffOut(BaseModel):
    id: int
    full_name: str
    email: str | None
    phone: str | None
    role: Literal["doctor", "receptionist"]
    is_active: bool
    created_at: datetime
    specialization: str | None
    license_number: str | None
    # Doctors: booked appointments still to come.
    upcoming_appointments: int


# ---------------- affected appointments (Step 8D) ----------------

class AffectedAppointmentOut(AppointmentOut):
    """An upcoming booking its doctor can no longer keep, and why, e.g.
    "The doctor is on leave that day"."""

    problem: str


class DoctorChoice(BaseModel):
    """A doctor the admin can move an affected appointment to."""

    id: int
    full_name: str
    specialization: str
    same_specialization: bool


class MoveAppointmentIn(BaseModel):
    doctor_id: int


# ---------------- patient and caregiver accounts (Step 8E) ----------------

class AdminPatientOut(PatientSummary):
    """A patient in the admin's Patients tab: who they are (no medical
    data), whether the record is archived (FR-27) and whether they can log in."""

    is_archived: bool
    user_id: int | None
    # None for walk-ins without an account.
    account_active: bool | None
    upcoming_appointments: int


class ArchivePatientOut(BaseModel):
    patient: AdminPatientOut
    # Booked appointments still to come that archiving cancelled.
    cancelled_appointments: int


class CaregiverAccountOut(BaseModel):
    id: int
    full_name: str
    email: str | None
    phone: str | None
    is_active: bool
    created_at: datetime
    # Patients who approved this caregiver.
    approved_patients: int


# ---------------- access log viewer (Step 8, FR-26) ----------------

class LogEntryOut(BaseModel):
    """One row of access_logs, for the admin (FR-25, FR-26)."""

    id: int
    created_at: datetime
    user_id: int
    user_name: str
    user_role: str
    patient_id: int | None  # None for actions on accounts, searches, ...
    patient_code: str | None
    patient_name: str | None
    action: str
    kind: str
    description: str  # e.g. "opened the record", "was refused: opened the record"
    details: str | None
    ip_address: str | None
