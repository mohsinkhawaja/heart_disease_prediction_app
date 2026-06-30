"""
Doctor Document Service for handling credential uploads and verification
"""
import os
from typing import List, Optional, Tuple
from datetime import datetime
from fastapi import UploadFile, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import and_, func

from app.models.user import User
from app.models.doctor_document import DoctorDocument
from app.schemas.doctor_document import (
    DoctorDocumentCreate,
    DoctorDocumentUpdate,
    DoctorVerificationRequest
)
from app.services.storage_service import get_storage

class DoctorDocumentService:
    def __init__(self, db: Session):
        self.db = db
        self.upload_dir = "uploads/doctor_documents"
        self.allowed_extensions = {'.pdf', '.jpg', '.jpeg', '.png', '.doc', '.docx'}
        self.max_file_size = 10 * 1024 * 1024  # 10MB
        self.storage = get_storage()

        if self.storage.backend == "local":
            os.makedirs(self.upload_dir, exist_ok=True)

    def _validate_file(self, file: UploadFile) -> Tuple[bool, str]:
        """Validate uploaded file"""
        # Check file extension
        file_ext = os.path.splitext(file.filename or "")[1].lower()
        if file_ext not in self.allowed_extensions:
            return False, f"File type {file_ext} not allowed. Allowed types: {', '.join(self.allowed_extensions)}"
        
        # Check file size (if available)
        if file.size and file.size > self.max_file_size:
            return False, f"File size exceeds maximum limit of {self.max_file_size // (1024*1024)}MB"
        
        return True, "Valid file"

    def _generate_file_path(self, doctor_id: int, filename: str, doc_type: str) -> str:
        """Generate unique storage key for document"""
        import uuid
        file_ext = os.path.splitext(filename)[1]
        unique_filename = f"{doctor_id}_{doc_type}_{uuid.uuid4().hex[:8]}{file_ext}"
        return f"{self.upload_dir}/{unique_filename}"

    async def upload_document(
        self, 
        file: UploadFile, 
        doctor_id: int, 
        document_type: str,
        is_primary: bool = False
    ) -> DoctorDocument:
        """Upload and store doctor credential document"""
        
        # Validate doctor exists
        doctor = self.db.query(User).filter(
            and_(User.id == doctor_id, User.user_type == "doctor")
        ).first()
        if not doctor:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Doctor not found"
            )

        # Validate file
        is_valid, message = self._validate_file(file)
        if not is_valid:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=message
            )

        # If this is primary document, unset other primary docs for this doctor
        if is_primary:
            self.db.query(DoctorDocument).filter(
                and_(
                    DoctorDocument.doctor_id == doctor_id,
                    DoctorDocument.is_primary == True
                )
            ).update({"is_primary": False})

        # Generate storage key and save file (local disk or R2)
        file_path = self._generate_file_path(doctor_id, file.filename or "document", document_type)

        try:
            self.storage.save(file.file, file_path)
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to save file: {str(e)}"
            )

        # Create database record
        document = DoctorDocument(
            doctor_id=doctor_id,
            document_type=document_type,
            document_name=file.filename or "document",
            file_path=file_path,
            file_size=file.size or 0,
            mime_type=file.content_type or "application/octet-stream",
            is_primary=is_primary,
            verification_status="pending"
        )

        self.db.add(document)
        self.db.commit()
        self.db.refresh(document)

        # Update doctor's verification status to under_review
        if doctor.verification_status == "pending":
            doctor.verification_status = "under_review"
            self.db.commit()

        return document

    def get_doctor_documents(self, doctor_id: int) -> List[DoctorDocument]:
        """Get all documents for a doctor"""
        return self.db.query(DoctorDocument).filter(
            DoctorDocument.doctor_id == doctor_id
        ).order_by(DoctorDocument.uploaded_at.desc()).all()

    def get_document_by_id(self, document_id: int, doctor_id: Optional[int] = None) -> Optional[DoctorDocument]:
        """Get document by ID with optional doctor filter"""
        query = self.db.query(DoctorDocument).filter(DoctorDocument.id == document_id)
        if doctor_id:
            query = query.filter(DoctorDocument.doctor_id == doctor_id)
        return query.first()

    def update_document_verification(
        self, 
        document_id: int, 
        verification_data: DoctorDocumentUpdate,
        admin_id: int
    ) -> DoctorDocument:
        """Update document verification status"""
        document = self.get_document_by_id(document_id)
        if not document:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Document not found"
            )

        # Update document
        if verification_data.verification_status:
            document.verification_status = verification_data.verification_status
            document.verified_by = admin_id
            document.verified_at = datetime.now()
        
        if verification_data.verification_notes:
            document.verification_notes = verification_data.verification_notes
        
        if verification_data.is_primary is not None:
            if verification_data.is_primary:
                # Unset other primary docs for this doctor
                self.db.query(DoctorDocument).filter(
                    and_(
                        DoctorDocument.doctor_id == document.doctor_id,
                        DoctorDocument.id != document_id,
                        DoctorDocument.is_primary == True
                    )
                ).update({"is_primary": False})
            document.is_primary = verification_data.is_primary

        self.db.commit()
        self.db.refresh(document)
        return document

    def verify_doctor(
        self, 
        doctor_id: int, 
        verification_data: DoctorVerificationRequest,
        admin_id: int
    ) -> User:
        """Complete doctor verification process"""
        doctor = self.db.query(User).filter(
            and_(User.id == doctor_id, User.user_type == "doctor")
        ).first()
        if not doctor:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Doctor not found"
            )

        # Update doctor verification status
        doctor.verification_status = verification_data.verification_status
        doctor.verification_notes = verification_data.verification_notes
        doctor.verified_by = admin_id
        doctor.verified_at = datetime.now()
        
        if verification_data.verification_status == "approved":
            doctor.is_approved = True
            doctor.is_verified = True
        elif verification_data.verification_status == "rejected":
            doctor.is_approved = False
            doctor.is_verified = False
            doctor.rejection_reason = verification_data.rejection_reason

        self.db.commit()
        self.db.refresh(doctor)
        return doctor

    def delete_document(self, document_id: int, doctor_id: Optional[int] = None) -> bool:
        """Delete document and its file"""
        document = self.get_document_by_id(document_id, doctor_id)
        if not document:
            return False

        # Delete physical file
        try:
            if self.storage.exists(document.file_path):
                self.storage.delete(document.file_path)
        except Exception as e:
            print(f"Warning: Could not delete file {document.file_path}: {e}")

        # Delete database record
        self.db.delete(document)
        self.db.commit()
        return True

    def get_pending_verifications(self) -> List[User]:
        """Get all doctors pending verification"""
        return self.db.query(User).filter(
            and_(
                User.user_type == "doctor",
                User.verification_status.in_(["pending", "under_review"])
            )
        ).order_by(User.created_at.desc()).all()

    def get_verification_statistics(self) -> dict:
        """Get verification statistics"""
        total_doctors = self.db.query(User).filter(User.user_type == "doctor").count()
        pending_count = self.db.query(User).filter(
            and_(User.user_type == "doctor", User.verification_status == "pending")
        ).count()
        under_review_count = self.db.query(User).filter(
            and_(User.user_type == "doctor", User.verification_status == "under_review")
        ).count()
        approved_count = self.db.query(User).filter(
            and_(User.user_type == "doctor", User.verification_status == "approved")
        ).count()
        rejected_count = self.db.query(User).filter(
            and_(User.user_type == "doctor", User.verification_status == "rejected")
        ).count()

        return {
            "total_doctors": total_doctors,
            "pending_verification": pending_count,
            "under_review": under_review_count,
            "approved": approved_count,
            "rejected": rejected_count
        }
