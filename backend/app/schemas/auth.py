from pydantic import BaseModel, EmailStr, validator
from typing import Optional
from datetime import datetime

class UserBase(BaseModel):
    email: EmailStr
    full_name: str
    phone: Optional[str] = None

# New schema for creating an admin user, bypassing the validator
class AdminCreate(UserBase):
    password: str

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

class UserLogin(BaseModel):
    email: EmailStr
    password: str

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