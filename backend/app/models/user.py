# app/models/user.py

import os
from sqlalchemy import Column, Integer, String, Boolean, DateTime, Float, Text
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base

class User(Base):
    """User model for patients, doctors, and admins"""
    __tablename__ = "users"
    
    # Basic Information
    id = Column(Integer, primary_key=True, index=True)
    email = Column(String(255), unique=True, index=True, nullable=False)
    full_name = Column(String(255), nullable=False)
    password_hash = Column(String(255), nullable=False)
    phone = Column(String(20), nullable=True)
    
    # User Type and Status
    user_type = Column(String(20), nullable=False)  # patient, doctor, admin
    is_active = Column(Boolean, default=True)  # <-- ADDED: For user activation/deactivation
    is_approved = Column(Boolean, default=False)  # For doctor approval
    is_verified = Column(Boolean, default=False)  # Email verification
    
    # Patient-specific fields
    age = Column(Integer, nullable=True)
    gender = Column(String(10), nullable=True)
    _medical_history = Column('medical_history', Text, nullable=True)
    emergency_contact = Column(String(100), nullable=True)
    blood_type = Column(String(5), nullable=True)
    
    # Doctor-specific fields
    specialization = Column(String(100), nullable=True)
    license_number = Column(String(50), nullable=True, unique=True)
    years_experience = Column(Integer, nullable=True)
    education = Column(Text, nullable=True)
    credentials_path = Column(String(500), nullable=True)  # Path to uploaded credentials
    verification_status = Column(String(50), default="pending")  # pending, under_review, approved, rejected
    verification_notes = Column(Text, nullable=True)  # Admin notes about verification
    verified_by = Column(Integer, nullable=True)  # Admin user ID who verified
    verified_at = Column(DateTime, nullable=True)  # When verification was completed
    rejection_reason = Column(Text, nullable=True)  # Reason for rejection if applicable

    # Profile & account linking
    profile_picture_path = Column(String(500), nullable=True)  # Path to uploaded avatar
    google_id = Column(String(255), nullable=True, unique=True)  # Set when a Google account is linked

    # Notification / privacy preferences
    notifications_enabled = Column(Boolean, default=True, nullable=False)
    email_notifications_enabled = Column(Boolean, default=True, nullable=False)
    profile_visibility = Column(String(20), default="standard", nullable=False)  # standard | private

    # Relationships
    documents = relationship("DoctorDocument", foreign_keys="[DoctorDocument.doctor_id]", back_populates="doctor")
    consultation_fee = Column(Float, nullable=True)
    rating = Column(Float, default=0.0)
    total_ratings = Column(Integer, default=0)
    
    # Timestamps and verification
    last_login = Column(DateTime(timezone=True), nullable=True)
    otp_code = Column(String(10), nullable=True)
    otp_expiry = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
    # The following two fields have been REMOVED as the OTP fields are used for this purpose
    # reset_token = Column(String(255), nullable=True)
    # reset_token_expiry = Column(DateTime(timezone=True), nullable=True)
    
    # Relationships
    ecg_records = relationship("ECGRecord", back_populates="patient", foreign_keys="ECGRecord.patient_id")
    reviewed_records = relationship("ECGRecord", back_populates="reviewed_by", foreign_keys="ECGRecord.reviewed_by_id")
    complaints_made = relationship("Complaint", back_populates="complainant", foreign_keys="Complaint.complainant_id")
    complaints_about = relationship("Complaint", back_populates="complained_about", foreign_keys="Complaint.complained_about_id")
    feedback_given = relationship("Feedback", back_populates="reviewer", foreign_keys="Feedback.reviewer_id")
    feedback_received = relationship("Feedback", back_populates="reviewee", foreign_keys="Feedback.reviewee_id")
    prescriptions = relationship("Prescription", back_populates="doctor", foreign_keys="Prescription.doctor_id")
    
    def __repr__(self):
        return f"<User(id={self.id}, email='{self.email}', type='{self.user_type}')>"
    
    @property
    def is_patient(self):
        """Check if user is a patient"""
        return self.user_type == "patient"
    
    @property
    def is_doctor(self):
        """Check if user is a doctor"""
        return self.user_type == "doctor"
    
    @property
    def is_admin(self):
        """Check if user is an admin"""
        return self.user_type == "admin"
    
    @property
    def display_name(self):
        """Get display name for the user"""
        if self.is_doctor and self.specialization:
            return f"Dr. {self.full_name} ({self.specialization})"
        return self.full_name

    @property
    def profile_picture_url(self):
        """Public URL for the uploaded avatar: an R2 public URL when object
        storage is configured, otherwise the local /profile_pictures static mount."""
        if not self.profile_picture_path:
            return None
        from app.services.storage_service import get_storage
        storage = get_storage()
        r2_url = storage.public_url(self.profile_picture_path)
        if r2_url:
            return r2_url
        return f"/profile_pictures/{os.path.basename(self.profile_picture_path)}"
    
    def update_rating(self, new_rating: float):
        """Update doctor's rating"""
        if self.is_doctor:
            total_score = self.rating * self.total_ratings + new_rating
            self.total_ratings += 1
            self.rating = total_score / self.total_ratings

    @property
    def medical_history(self):  # type: ignore
        return self._medical_history if self._medical_history else None

    @medical_history.setter
    def medical_history(self, value):  # type: ignore
        self._medical_history = value if value else None