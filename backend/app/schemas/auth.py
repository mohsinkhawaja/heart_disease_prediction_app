from pydantic import BaseModel, EmailStr, validator
from typing import Optional
from datetime import datetime

class UserBase(BaseModel):
    email: EmailStr
    full_name: str
    phone: Optional[str] = None

# Patient-specific registration schema
class PatientCreate(UserBase):
    password: str
    age: Optional[int] = None
    gender: Optional[str] = None
    medical_history: Optional[str] = None
    emergency_contact: Optional[str] = None
    blood_type: Optional[str] = None
    
    @validator('password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

# Doctor-specific registration schema
class DoctorCreate(UserBase):
    password: str
    specialization: str  # Required for doctors
    license_number: str  # Required for doctors
    years_experience: int  # Required for doctors
    education: str  # Required for doctors
    consultation_fee: Optional[float] = None
    
    @validator('password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

# Generic user creation (for backward compatibility - DEPRECATED)
class UserCreate(UserBase):
    password: str
    user_type: str
    
    # Patient-specific fields
    age: Optional[int] = None
    gender: Optional[str] = None
    medical_history: Optional[str] = None
    emergency_contact: Optional[str] = None
    blood_type: Optional[str] = None
    
    # Doctor-specific fields
    specialization: Optional[str] = None
    license_number: Optional[str] = None
    years_experience: Optional[int] = None
    education: Optional[str] = None
    consultation_fee: Optional[float] = None
    
    @validator('user_type')
    def validate_user_type(cls, v):
        if v not in ['patient', 'doctor']:
            raise ValueError('User type must be patient or doctor')
        return v
    
    @validator('password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

# Admin creation schema
class AdminCreate(UserBase):
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

# Base response with common fields
class UserResponseBase(UserBase):
    id: int
    user_type: str
    is_active: bool
    is_approved: bool
    is_verified: bool
    created_at: datetime
    
    class Config:
        from_attributes = True

# Patient-specific response
class PatientResponse(UserResponseBase):
    age: Optional[int] = None
    gender: Optional[str] = None
    medical_history: Optional[str] = None
    emergency_contact: Optional[str] = None
    blood_type: Optional[str] = None

# Doctor-specific response
class DoctorResponse(UserResponseBase):
    specialization: Optional[str] = None
    license_number: Optional[str] = None
    years_experience: Optional[int] = None
    education: Optional[str] = None
    consultation_fee: Optional[float] = None
    rating: Optional[float] = None
    total_ratings: Optional[int] = None

# Admin-specific response (only base fields, no extra fields)
class AdminResponse(UserResponseBase):
    pass

# Generic user response (for backward compatibility - shows all fields)
class UserResponse(UserBase):
    id: int
    user_type: str
    is_active: bool
    is_approved: bool
    is_verified: bool
    created_at: datetime
    
    # Patient-specific fields
    age: Optional[int] = None
    gender: Optional[str] = None
    medical_history: Optional[str] = None
    
    # Doctor-specific fields
    specialization: Optional[str] = None
    years_experience: Optional[int] = None
    rating: Optional[float] = None
    total_ratings: Optional[int] = None

    # Profile & preferences
    profile_picture_url: Optional[str] = None
    google_id: Optional[str] = None
    notifications_enabled: bool = True
    email_notifications_enabled: bool = True
    profile_visibility: str = "standard"

    class Config:
        from_attributes = True

class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserResponse

class RefreshTokenRequest(BaseModel):
    refresh_token: str

class PasswordResetRequest(BaseModel):
    email: EmailStr

class PasswordResetConfirm(BaseModel):
    email: EmailStr
    new_password: str
    
    @validator('new_password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

class OTPVerificationRequest(BaseModel):
    email: EmailStr
    otp_code: str

class ChangePasswordRequest(BaseModel):
    current_password: str
    new_password: str
    
    @validator('new_password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

class UserUpdateRequest(BaseModel):
    full_name: Optional[str] = None
    phone: Optional[str] = None
    
    # Patient-specific fields
    age: Optional[int] = None
    gender: Optional[str] = None
    medical_history: Optional[str] = None
    emergency_contact: Optional[str] = None
    blood_type: Optional[str] = None
    
    # Doctor-specific fields
    specialization: Optional[str] = None
    years_experience: Optional[int] = None
    education: Optional[str] = None
    consultation_fee: Optional[float] = None

class GoogleLinkRequest(BaseModel):
    """Payload to link/verify a Google account against the currently authenticated user."""
    id_token: str

class PreferencesUpdateRequest(BaseModel):
    notifications_enabled: Optional[bool] = None
    email_notifications_enabled: Optional[bool] = None
    profile_visibility: Optional[str] = None

    @validator('profile_visibility')
    def validate_visibility(cls, v):
        if v is not None and v not in ('standard', 'private'):
            raise ValueError('profile_visibility must be "standard" or "private"')
        return v

class GoogleAuthRequest(BaseModel):
    """Payload for Google OAuth token exchange.
    The frontend should send the ID token obtained from GoogleSignIn along with optional
    desired user_type (defaults to patient) and profile hints when first provisioning.
    """
    id_token: str
    user_type: Optional[str] = "patient"  # patient or doctor (doctor still requires approval)
    full_name: Optional[str] = None
    email: Optional[EmailStr] = None  # Will be overridden by token's email if present
    # Doctor optional onboarding fields
    specialization: Optional[str] = None
    years_experience: Optional[int] = None
    license_number: Optional[str] = None