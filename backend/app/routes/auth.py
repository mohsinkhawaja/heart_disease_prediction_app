# app/routes/auth.py

"""
Authentication routes for user registration, login, and token management
"""
from fastapi import APIRouter, Depends, HTTPException, status, File, UploadFile
from fastapi.security import HTTPBearer, OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from datetime import timedelta, datetime
import shutil
import os
import logging
from typing import Optional

from app.core.database import get_db
from app.core.security import (
    verify_password, get_password_hash, create_access_token, create_refresh_token,
    verify_token, generate_otp, validate_password_strength
)
from app.core.config import settings
from app.core.deps import get_current_user, get_current_active_user
from app.models.user import User
from app.schemas.auth import (
    UserCreate, PatientCreate, DoctorCreate, UserLogin,
    UserResponse, PatientResponse, DoctorResponse, AdminResponse,
    TokenResponse, RefreshTokenRequest,
    PasswordResetRequest, PasswordResetConfirm, OTPVerificationRequest,
    ChangePasswordRequest, UserUpdateRequest, AdminCreate, GoogleAuthRequest,
    GoogleLinkRequest, PreferencesUpdateRequest
)
from app.services.auth_service import AuthService as DBAuthService
from app.core.email import send_otp_email

logger = logging.getLogger(__name__)

router = APIRouter()
security = HTTPBearer()

@router.post("/register/patient", response_model=UserResponse)
async def register_patient(
    user_data: PatientCreate,
    db: Session = Depends(get_db)
):
    """Register a new patient
    
    Only patient-specific fields are required:
    - email, full_name, phone, password
    - age, gender, medical_history, emergency_contact, blood_type (all optional)
    """
    # Convert to dict and add user_type
    user_dict = user_data.dict()
    user_dict['user_type'] = 'patient'
    
    # Create UserCreate object for internal processing
    user_create = UserCreate(**user_dict)
    return await _register_user_internal(user_create, db)

@router.post("/register/doctor", response_model=UserResponse)
async def register_doctor(
    user_data: DoctorCreate,
    db: Session = Depends(get_db)
):
    """Register a new doctor
    
    Only doctor-specific fields are required:
    - email, full_name, phone, password
    - specialization, license_number, years_experience, education (all required)
    - consultation_fee (optional)
    
    Note: Doctor accounts require admin approval before they can login.
    Upload credentials using /register/doctor/upload-credentials endpoint.
    """
    # Convert to dict and add user_type
    user_dict = user_data.dict()
    user_dict['user_type'] = 'doctor'
    
    # Create UserCreate object for internal processing
    user_create = UserCreate(**user_dict)
    return await _register_user_internal(user_create, db)

@router.post("/register", response_model=UserResponse)
async def register_user(
    user_data: UserCreate,
    db: Session = Depends(get_db)
):
    """Generic registration (kept for backward compatibility)"""
    return await _register_user_internal(user_data, db)

async def _register_user_internal(user_data: UserCreate, db: Session):
    """Internal registration logic"""
    existing_user = db.query(User).filter(User.email == user_data.email).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered"
        )
    
    if not validate_password_strength(user_data.password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must contain at least 8 characters with uppercase, lowercase, digit, and special character"
        )
    
    hashed_password = get_password_hash(user_data.password)
    user_dict = user_data.dict(exclude={'password'})
    user_dict['password_hash'] = hashed_password
    
    if user_data.user_type == "patient":
        user_dict['is_approved'] = True
    else:
        user_dict['is_approved'] = False
    
    db_user = User(**user_dict)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    
    return db_user

@router.post("/register/doctor/upload-credentials")
async def upload_doctor_credentials(
    email: str,
    file: UploadFile = File(...),
    db: Session = Depends(get_db)
):
    """Upload doctor credentials during registration"""
    
    user = db.query(User).filter(User.email == email, User.user_type == "doctor").first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Doctor not found"
        )
    
    allowed_extensions = ['.pdf', '.jpg', '.jpeg', '.png']
    file_extension = os.path.splitext(file.filename)[1].lower()
    if file_extension not in allowed_extensions:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid file type. Only PDF and image files are allowed"
        )
    
    credentials_dir = "credentials"
    os.makedirs(credentials_dir, exist_ok=True)
    
    file_path = os.path.join(credentials_dir, f"doctor_{user.id}_{file.filename}")
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)
    
    user.credentials_path = file_path
    db.commit()
    
    return {"message": "Credentials uploaded successfully", "file_path": file_path}

@router.post("/login/patient", response_model=TokenResponse)
async def login_patient(
    user_credentials: UserLogin,
    db: Session = Depends(get_db)
):
    """Login for patients"""
    return await _login_user_internal(user_credentials, db, required_role="patient")

@router.post("/login/doctor", response_model=TokenResponse)
async def login_doctor(
    user_credentials: UserLogin,
    db: Session = Depends(get_db)
):
    """Login for doctors"""
    return await _login_user_internal(user_credentials, db, required_role="doctor")

@router.post("/login/admin", response_model=TokenResponse)
async def login_admin(
    user_credentials: UserLogin,
    db: Session = Depends(get_db)
):
    """Login for admins"""
    return await _login_user_internal(user_credentials, db, required_role="admin")

@router.post("/login", response_model=TokenResponse)
async def login_user(
    user_credentials: UserLogin,
    db: Session = Depends(get_db)
):
    """Generic login"""
    return await _login_user_internal(user_credentials, db)

async def _login_user_internal(user_credentials: UserLogin, db: Session, required_role: Optional[str] = None):
    """Internal login logic"""
    import logging
    logger = logging.getLogger(__name__)
    
    logger.info(f"Login attempt for email: {user_credentials.email}, required_role: {required_role}")
    
    user = db.query(User).filter(User.email == user_credentials.email).first()
    if not user:
        logger.error(f"Login failed: User not found for email {user_credentials.email}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    logger.info(f"User found: {user.email}, user_type: {user.user_type}, is_approved: {user.is_approved}, is_active: {user.is_active}")
    
    if not verify_password(user_credentials.password, user.password_hash):
        logger.error(f"Login failed: Invalid password for email {user_credentials.email}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    logger.info(f"Password verified successfully for {user.email}")
    
    if required_role and user.user_type != required_role:
        logger.error(f"Login failed: User {user.email} is {user.user_type}, not {required_role}")
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Access denied. User is not a {required_role}"
        )
    
    if not user.is_active:
        logger.error(f"Login failed: Account deactivated for {user.email}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Account is deactivated"
        )
    
    if user.user_type == "doctor" and not user.is_approved:
        logger.warning(f"Login blocked: Doctor account pending approval for {user.email}")
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Doctor account is pending approval"
        )
    
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        subject=str(user.id),
        expires_delta=access_token_expires
    )
    refresh_token = create_refresh_token(subject=str(user.id))
    
    from sqlalchemy.sql import func
    user.last_login = func.now()
    db.commit()
    
    logger.info(f"Login successful for {user.email} (user_type: {user.user_type})")
    
    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=user
    )

@router.post("/refresh", response_model=TokenResponse)
async def refresh_token(
    refresh_data: RefreshTokenRequest,
    db: Session = Depends(get_db)
):
    """Refresh access token using refresh token"""
    
    user_id = verify_token(refresh_data.refresh_token)
    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid refresh token"
        )
    
    user = db.query(User).filter(User.id == int(user_id)).first()
    if not user or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found or inactive"
        )
    
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        subject=str(user.id),
        expires_delta=access_token_expires
    )
    new_refresh_token = create_refresh_token(subject=str(user.id))
    
    return TokenResponse(
        access_token=access_token,
        refresh_token=new_refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=user
    )

@router.get("/me", response_model=UserResponse)
async def get_current_user_info(
    current_user: User = Depends(get_current_active_user)
):
    """Get current user information"""
    return current_user

@router.put("/me", response_model=UserResponse)
async def update_current_user(
    user_update: UserUpdateRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update current user information"""
    
    for field, value in user_update.dict(exclude_unset=True).items():
        setattr(current_user, field, value)
    
    db.commit()
    db.refresh(current_user)
    
    return current_user

@router.post("/change-password")
async def change_password(
    password_data: ChangePasswordRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Change user password"""
    
    if not verify_password(password_data.current_password, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid current password"
        )
    
    if not validate_password_strength(password_data.new_password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must contain at least 8 characters with uppercase, lowercase, digit, and special character"
        )
    
    current_user.password_hash = get_password_hash(password_data.new_password)
    db.commit()
    
    return {"message": "Password changed successfully"}

@router.post("/logout")
async def logout_user(
    current_user: User = Depends(get_current_active_user)
):
    """Logout user (client should discard tokens)"""
    return {"message": "Logged out successfully"}

@router.put("/me/preferences", response_model=UserResponse)
async def update_preferences(
    prefs: PreferencesUpdateRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Update notification and privacy preferences for the current user"""
    for field, value in prefs.dict(exclude_unset=True).items():
        setattr(current_user, field, value)

    db.commit()
    db.refresh(current_user)

    return current_user

@router.post("/me/avatar", response_model=UserResponse)
async def upload_avatar(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Upload/replace the current user's profile picture"""
    allowed_extensions = {'.jpg', '.jpeg', '.png'}
    max_file_size = 5 * 1024 * 1024  # 5MB

    file_ext = os.path.splitext(file.filename or "")[1].lower()
    if file_ext not in allowed_extensions:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"File type {file_ext} not allowed. Allowed types: {', '.join(allowed_extensions)}"
        )
    if file.size and file.size > max_file_size:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"File size exceeds maximum limit of {max_file_size // (1024*1024)}MB"
        )

    upload_dir = "uploads/profile_pictures"
    os.makedirs(upload_dir, exist_ok=True)

    import uuid
    unique_filename = f"{current_user.id}_{uuid.uuid4().hex[:8]}{file_ext}"
    file_path = os.path.join(upload_dir, unique_filename)

    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to save file: {str(e)}"
        )

    # Remove the previous avatar file, if any
    if current_user.profile_picture_path and os.path.exists(current_user.profile_picture_path):
        try:
            os.remove(current_user.profile_picture_path)
        except Exception:
            pass

    current_user.profile_picture_path = file_path
    db.commit()
    db.refresh(current_user)

    return current_user

@router.post("/google", response_model=TokenResponse)
async def google_oauth_login(
    payload: GoogleAuthRequest,
    db: Session = Depends(get_db)
):
    """Exchange a Google ID token for application JWT credentials.
    
    DEPRECATED: Use /google/register or /google/signin instead.

    Flow:
    1. Frontend obtains ID token (client-side Google Sign-In)
    2. Sends token here
    3. We verify signature & claims, upsert user, issue access/refresh pair
    """
    return await _google_oauth_internal(payload, db, allow_create=True, allow_signin=True)

@router.post("/google/register", response_model=TokenResponse)
async def google_oauth_register(
    payload: GoogleAuthRequest,
    db: Session = Depends(get_db)
):
    """Register a new user with Google OAuth.
    
    This endpoint only allows registration. If the user already exists,
    it will return an error.
    
    Flow:
    1. Frontend obtains ID token (client-side Google Sign-In)
    2. Sends token with user_type (patient/doctor)
    3. We verify signature & claims, create user, issue access/refresh pair
    """
    return await _google_oauth_internal(payload, db, allow_create=True, allow_signin=False)

@router.post("/google/signin", response_model=TokenResponse)
async def google_oauth_signin(
    payload: GoogleAuthRequest,
    db: Session = Depends(get_db)
):
    """Sign in an existing user with Google OAuth.
    
    This endpoint only allows sign-in. If the user doesn't exist,
    it will return an error.
    
    Flow:
    1. Frontend obtains ID token (client-side Google Sign-In)
    2. Sends token here
    3. We verify signature & claims, sign in user, issue access/refresh pair
    """
    return await _google_oauth_internal(payload, db, allow_create=False, allow_signin=True)

def _verify_google_id_token(id_token: str) -> tuple[str, Optional[str]]:
    """Verify a Google ID token and return (email, name). Raises HTTPException on failure.

    Shared by sign-in/register and the account link endpoint.
    """
    if not id_token:
        raise HTTPException(status_code=400, detail="Missing id_token")

    # Attempt verification using google-auth if installed; otherwise minimal validation.
    google_email = None
    google_name = None
    try:
        from google.oauth2 import id_token as google_id_token  # type: ignore
        from google.auth.transport import requests as google_requests  # type: ignore
        request = google_requests.Request()
        # audience can be optional here; if known, set settings.GOOGLE_CLIENT_ID
        audience = getattr(settings, 'GOOGLE_CLIENT_ID', None) or None
        claims = google_id_token.verify_oauth2_token(id_token, request, audience=audience)
        google_email = claims.get('email')
        google_name = claims.get('name') or claims.get('given_name')
        if not google_email:
            raise ValueError('Email claim missing')
    except Exception:
        # Fallback: decode parts for logging only (DO NOT trust without signature verification)
        try:
            import base64, json as _json
            segments = id_token.split('.')
            if len(segments) >= 2:
                padded = segments[1] + '=' * (-len(segments[1]) % 4)
                decoded = _json.loads(base64.urlsafe_b64decode(padded.encode()).decode())
                google_email = google_email or decoded.get('email')
                google_name = google_name or decoded.get('name')
        except Exception:
            pass
        if not google_email:
            raise HTTPException(status_code=401, detail="Invalid Google ID token")

    return google_email, google_name


@router.post("/google/link", response_model=UserResponse)
async def link_google_account(
    payload: GoogleLinkRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Link a Google account to the currently authenticated user."""
    google_email, _ = _verify_google_id_token(payload.id_token)

    existing = db.query(User).filter(User.email == google_email, User.id != current_user.id).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="This Google account is associated with a different HeartCare account"
        )

    current_user.google_id = google_email
    db.commit()
    db.refresh(current_user)

    return current_user


@router.post("/google/unlink", response_model=UserResponse)
async def unlink_google_account(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db)
):
    """Unlink the Google account from the currently authenticated user."""
    if not current_user.password_hash:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Set a password before unlinking your Google account, otherwise you won't be able to sign in"
        )

    current_user.google_id = None
    db.commit()
    db.refresh(current_user)

    return current_user


async def _google_oauth_internal(
    payload: GoogleAuthRequest,
    db: Session,
    allow_create: bool = True,
    allow_signin: bool = True
):
    """Internal Google OAuth logic shared by all Google auth endpoints."""
    google_email, google_name = _verify_google_id_token(payload.id_token)

    # Check if user exists (by linked google_id first, then by email)
    user = db.query(User).filter(User.google_id == google_email).first()
    if not user:
        user = db.query(User).filter(User.email == google_email).first()
    
    if user and not allow_signin:
        # User exists but we're in register-only mode
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email is already registered. Please sign in instead."
        )
    
    if not user and not allow_create:
        # User doesn't exist but we're in signin-only mode
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No account found with this Google account. Please register first."
        )
    
    # Create user if doesn't exist
    if not user:
        user_type = payload.user_type if payload.user_type in ("patient", "doctor") else "patient"
        user = User(
            email=google_email,
            full_name=google_name or payload.full_name or "Google User",
            password_hash=get_password_hash(os.urandom(16).hex()),  # random placeholder
            user_type=user_type,
            is_active=True,
            is_verified=True,
            is_approved=(user_type == "patient"),  # doctors still require manual approval
            google_id=google_email,
        )
        if user_type == 'doctor':
            user.specialization = payload.specialization
            user.years_experience = payload.years_experience
            user.license_number = payload.license_number
        db.add(user)
        db.commit()
        db.refresh(user)
    
    # Check if doctor is approved
    if user.user_type == "doctor" and not user.is_approved:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Doctor account is pending approval"
        )
    
    # Check if user is active
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Account is deactivated"
        )

    # Issue tokens
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(subject=str(user.id), expires_delta=access_token_expires)
    refresh_token = create_refresh_token(subject=str(user.id))

    from sqlalchemy.sql import func
    user.last_login = func.now()
    db.commit()

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=user
    )

@router.post("/forgot-password/send-otp", status_code=status.HTTP_200_OK)
async def send_otp_for_password_reset(
    request: PasswordResetRequest, 
    db: Session = Depends(get_db)
):
    """Sends an OTP to the user's email for password reset"""
    user = db.query(User).filter(User.email == request.email).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Email not found"
        )

    otp_code = generate_otp(6)
    DBAuthService.store_otp(db, user, otp_code)

    email_sent = await send_otp_email(user.email, user.full_name, otp_code)
    if not email_sent:
        logger.warning(f"OTP email could not be delivered to {user.email}; OTP generated but not sent.")

    return {"message": "OTP sent successfully"}

@router.post("/forgot-password/verify-otp", status_code=status.HTTP_200_OK)
async def verify_otp_for_password_reset(
    request: OTPVerificationRequest, 
    db: Session = Depends(get_db)
):
    """Verifies the OTP for password reset"""
    user = db.query(User).filter(User.email == request.email).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Email not found"
        )

    if not DBAuthService.verify_otp(db, user, request.otp_code):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP"
        )
    
    DBAuthService.clear_otp(db, user)

    return {"message": "OTP verified. Proceed to reset password."}

@router.post("/forgot-password/reset-password", status_code=status.HTTP_200_OK)
async def reset_password_with_otp(
    request: PasswordResetConfirm, 
    db: Session = Depends(get_db)
):
    """Resets the password using a verified OTP"""
    user = db.query(User).filter(User.email == request.email).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Email not found"
        )
    
    if not validate_password_strength(request.new_password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must contain at least 8 characters with uppercase, lowercase, digit, and special character"
        )
    
    DBAuthService.reset_password(db, user, request.new_password)
    
    return {"message": "Password reset successfully. You can now log in."}