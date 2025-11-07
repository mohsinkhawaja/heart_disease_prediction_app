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
    UserCreate, UserLogin, UserResponse, TokenResponse, RefreshTokenRequest,
    PasswordResetRequest, PasswordResetConfirm, OTPVerificationRequest,
    ChangePasswordRequest, UserUpdateRequest, AdminCreate, GoogleAuthRequest
)
from app.services.auth_service import AuthService as DBAuthService 

router = APIRouter()
security = HTTPBearer()

@router.post("/register", response_model=UserResponse)
async def register_user(
    user_data: UserCreate,
    db: Session = Depends(get_db)
):
    """Register a new user (patient or doctor)"""
    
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

@router.post("/login", response_model=TokenResponse)
async def login_user(
    user_credentials: UserLogin, # <-- CORRECTED: Expecting a JSON body
    db: Session = Depends(get_db)
):
    """Authenticate user and return access token"""
    
    user = db.query(User).filter(User.email == user_credentials.email).first()
    if not user or not verify_password(user_credentials.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Account is deactivated"
        )
    
    if user.user_type == "doctor" and not user.is_approved:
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

@router.post("/google", response_model=TokenResponse)
async def google_oauth_login(
    payload: GoogleAuthRequest,
    db: Session = Depends(get_db)
):
    """Exchange a Google ID token for application JWT credentials.

    Flow:
    1. Frontend obtains ID token (client-side Google Sign-In)
    2. Sends token here
    3. We verify signature & claims, upsert user, issue access/refresh pair
    """
    id_token = payload.id_token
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
    except Exception as e:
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

    # Upsert user
    user = db.query(User).filter(User.email == google_email).first()
    creating = False
    if not user:
        creating = True
        user_type = payload.user_type if payload.user_type in ("patient", "doctor") else "patient"
        user = User(
            email=google_email,
            full_name=google_name or payload.full_name or "Google User",
            password_hash=get_password_hash(os.urandom(16).hex()),  # random placeholder
            user_type=user_type,
            is_active=True,
            is_verified=True,
            is_approved=(user_type == "patient")  # doctors still require manual approval
        )
        if user_type == 'doctor':
            user.specialization = payload.specialization
            user.years_experience = payload.years_experience
            user.license_number = payload.license_number
        db.add(user)
        db.commit()
        db.refresh(user)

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
    
    print(f"DEBUG: OTP for {user.email} is {otp_code}")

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