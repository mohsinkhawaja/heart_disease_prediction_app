"""
Authentication service for handling user authentication and authorization
"""
from typing import Optional, Dict, Any
from sqlalchemy.orm import Session
from datetime import datetime, timedelta
import secrets
import string

from app.core.security import verify_password, get_password_hash, create_access_token, create_refresh_token
from app.core.config import settings
from app.models.user import User

class AuthService:
    """Service class for authentication operations"""
    
    def __init__(self, db: Session):
        self.db = db
    
    @staticmethod
    def authenticate_user(db: Session, email: str, password: str) -> Optional[User]:
        """
        Authenticate a user by email and password.
        Returns the user object if successful, otherwise None.
        """
        user = db.query(User).filter(User.email == email).first()
        if user and verify_password(password, user.password_hash):
            return user
        return None
    @staticmethod
    def store_otp(db: Session, user: User, otp_code: str):
        """
        Stores an OTP and its expiry time for a user.
        """
        user.reset_token = otp_code
        user.reset_token_expiry = datetime.utcnow() + timedelta(minutes=settings.OTP_EXPIRE_MINUTES)
        db.commit()

    @staticmethod
    def verify_otp(db: Session, user: User, otp_code: str) -> bool:
        """
        Verifies if the provided OTP is valid and not expired.
        """
        if user.reset_token == otp_code and user.reset_token_expiry > datetime.utcnow():
            # Invalidate the OTP after successful verification
            user.reset_token = None
            user.reset_token_expiry = None
            db.commit()
            return True
        return False

    @staticmethod
    def reset_password(db: Session, user: User, new_password: str):
        """
        Resets the user's password.
        """
        user.password_hash = get_password_hash(new_password)
        user.reset_token = None
        user.reset_token_expiry = None
        db.commit()
        
    def create_user(self, user_data: Dict[str, Any]) -> User:
        """Create a new user"""
        # Hash password
        if 'password' in user_data:
            user_data['password_hash'] = get_password_hash(user_data.pop('password'))
        
        # Set default values
        if user_data.get('user_type') == 'patient':
            user_data['is_approved'] = True
        else:
            user_data['is_approved'] = False
        
        user_data['is_verified'] = False
        user_data['is_active'] = True
        
        user = User(**user_data)
        self.db.add(user)
        self.db.commit()
        self.db.refresh(user)
        
        return user
    
    def generate_tokens(self, user: User) -> Dict[str, Any]:
        """Generate access and refresh tokens for user"""
        access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
        access_token = create_access_token(
            subject=str(user.id),
            expires_delta=access_token_expires
        )
        refresh_token = create_refresh_token(subject=str(user.id))
        
        return {
            "access_token": access_token,
            "refresh_token": refresh_token,
            "token_type": "bearer",
            "expires_in": settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
        }
    
    def verify_email(self, user_id: int, verification_code: str) -> bool:
        """Verify user email with verification code"""
        user = self.db.query(User).filter(User.id == user_id).first()
        if not user:
            return False
        
        # In a real implementation, you would check the verification code
        # For now, we'll just mark as verified
        user.is_verified = True
        self.db.commit()
        
        return True
    
    def generate_otp(self, user: User) -> str:
        """Generate and store OTP for user"""
        otp = ''.join(secrets.choice(string.digits) for _ in range(6))
        
        user.otp_code = otp
        user.otp_expiry = datetime.utcnow() + timedelta(minutes=10)
        self.db.commit()
        
        return otp
    
    def verify_otp(self, email: str, otp_code: str) -> bool:
        """Verify OTP code for user"""
        user = self.db.query(User).filter(User.email == email).first()
        if not user:
            return False
        
        if not user.otp_code or not user.otp_expiry:
            return False
        
        if datetime.utcnow() > user.otp_expiry:
            return False
        
        if user.otp_code != otp_code:
            return False
        
        # Clear OTP after successful verification
        user.otp_code = None
        user.otp_expiry = None
        user.is_verified = True
        self.db.commit()
        
        return True
    
    def reset_password(self, email: str, new_password: str, reset_token: str) -> bool:
        """Reset user password with reset token"""
        user = self.db.query(User).filter(User.email == email).first()
        if not user:
            return False
        
        if not user.reset_token or not user.reset_token_expiry:
            return False
        
        if datetime.utcnow() > user.reset_token_expiry:
            return False
        
        if user.reset_token != reset_token:
            return False
        
        # Update password and clear reset token
        user.password_hash = get_password_hash(new_password)
        user.reset_token = None
        user.reset_token_expiry = None
        self.db.commit()
        
        return True
    
    def generate_password_reset_token(self, email: str) -> Optional[str]:
        """Generate password reset token for user"""
        user = self.db.query(User).filter(User.email == email).first()
        if not user:
            return None
        
        reset_token = secrets.token_urlsafe(32)
        user.reset_token = reset_token
        user.reset_token_expiry = datetime.utcnow() + timedelta(hours=1)
        self.db.commit()
        
        return reset_token
    
    def update_last_login(self, user: User) -> None:
        """Update user's last login timestamp"""
        user.last_login = datetime.utcnow()
        self.db.commit()
    
    def deactivate_user(self, user_id: int) -> bool:
        """Deactivate user account"""
        user = self.db.query(User).filter(User.id == user_id).first()
        if not user:
            return False
        
        user.is_active = False
        self.db.commit()
        
        return True
    
    def activate_user(self, user_id: int) -> bool:
        """Activate user account"""
        user = self.db.query(User).filter(User.id == user_id).first()
        if not user:
            return False
        
        user.is_active = True
        self.db.commit()
        
        return True
    
    def approve_doctor(self, doctor_id: int) -> bool:
        """Approve doctor registration"""
        doctor = self.db.query(User).filter(
            User.id == doctor_id,
            User.user_type == "doctor"
        ).first()
        
        if not doctor:
            return False
        
        doctor.is_approved = True
        doctor.is_verified = True
        self.db.commit()
        
        return True
    
    def reject_doctor(self, doctor_id: int) -> bool:
        """Reject doctor registration"""
        doctor = self.db.query(User).filter(
            User.id == doctor_id,
            User.user_type == "doctor"
        ).first()
        
        if not doctor:
            return False
        
        # In a real implementation, you might want to soft delete or mark as rejected
        self.db.delete(doctor)
        self.db.commit()
        
        return True
    
    def change_password(self, user: User, current_password: str, new_password: str) -> bool:
        """Change user password"""
        if not verify_password(current_password, user.password_hash):
            return False
        
        user.password_hash = get_password_hash(new_password)
        self.db.commit()
        
        return True
    
    def get_user_by_id(self, user_id: int) -> Optional[User]:
        """Get user by ID"""
        return self.db.query(User).filter(User.id == user_id).first()
    
    def get_user_by_email(self, email: str) -> Optional[User]:
        """Get user by email"""
        return self.db.query(User).filter(User.email == email).first()
    
    def update_user_profile(self, user: User, update_data: Dict[str, Any]) -> User:
        """Update user profile information"""
        for field, value in update_data.items():
            if hasattr(user, field) and value is not None:
                setattr(user, field, value)
        
        self.db.commit()
        self.db.refresh(user)
        
        return user
