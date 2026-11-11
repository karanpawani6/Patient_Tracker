from datetime import datetime
from typing import Literal

from pydantic import BaseModel, EmailStr, Field, model_validator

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