"""
Doctor Document model for handling verification documents
"""
from sqlalchemy import Column, Integer, String, DateTime, Boolean, ForeignKey, Text
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base

class DoctorDocument(Base):
    __tablename__ = "doctor_documents"

    id = Column(Integer, primary_key=True, index=True)
    doctor_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    document_type = Column(String(100), nullable=False)  # license, degree, certificate, etc.
    document_name = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    file_size = Column(Integer, nullable=False)
    mime_type = Column(String(100), nullable=False)
    verification_status = Column(String(50), default="pending")  # pending, approved, rejected
    verification_notes = Column(Text, nullable=True)
    verified_by = Column(Integer, ForeignKey("users.id"), nullable=True)  # Admin who verified
    verified_at = Column(DateTime, nullable=True)
    is_primary = Column(Boolean, default=False)  # Primary credential document
    uploaded_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())

    # Relationships
    doctor = relationship("User", foreign_keys=[doctor_id], back_populates="documents")
    verified_by_admin = relationship("User", foreign_keys=[verified_by])

    @property
    def file_name_display(self):
        """Get display-friendly file name"""
        return self.document_name.replace("_", " ").title()

    @property
    def is_approved(self):
        return self.verification_status == "approved"

    @property
    def is_rejected(self):
        return self.verification_status == "rejected"

    @property
    def is_pending(self):
        return self.verification_status == "pending"
