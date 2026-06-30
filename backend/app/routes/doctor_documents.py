"""
Doctor document management routes
"""
from fastapi import APIRouter, Depends, UploadFile, File, Form, HTTPException, status
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from typing import List, Optional
import io

from app.core.database import get_db
from app.core.deps import get_current_doctor_user, get_current_admin_user
from app.models.user import User
from app.services.doctor_document_service import DoctorDocumentService
from app.services.storage_service import get_storage
from app.schemas.doctor_document import (
    DoctorDocumentResponse,
    DoctorDocumentListResponse,
    DoctorDocumentUpdate,
    DoctorVerificationRequest,
    DoctorVerificationResponse
)

router = APIRouter(prefix="/api/doctor/documents", tags=["Doctor Documents"])
admin_router = APIRouter(prefix="/api/admin/doctor-verification", tags=["Doctor Verification"])

@router.post("/upload", response_model=DoctorDocumentResponse)
async def upload_doctor_document(
    file: UploadFile = File(...),
    document_type: str = Form(...),
    is_primary: bool = Form(False),
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Upload doctor credential document"""
    service = DoctorDocumentService(db)
    document = await service.upload_document(
        file=file,
        doctor_id=current_doctor.id,
        document_type=document_type,
        is_primary=is_primary
    )
    return document

@router.get("/", response_model=List[DoctorDocumentResponse])
async def get_my_documents(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get all documents for current doctor"""
    service = DoctorDocumentService(db)
    documents = service.get_doctor_documents(current_doctor.id)
    return documents

@router.get("/{document_id}/download")
async def download_document(
    document_id: int,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Download doctor document"""
    service = DoctorDocumentService(db)
    document = service.get_document_by_id(document_id, current_doctor.id)
    
    if not document:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Document not found"
        )
    
    storage = get_storage()
    if not storage.exists(document.file_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="File not found on server"
        )

    return StreamingResponse(
        io.BytesIO(storage.read(document.file_path)),
        media_type=document.mime_type,
        headers={"Content-Disposition": f'attachment; filename="{document.document_name}"'}
    )

@router.delete("/{document_id}")
async def delete_document(
    document_id: int,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Delete doctor document"""
    service = DoctorDocumentService(db)
    success = service.delete_document(document_id, current_doctor.id)
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Document not found"
        )
    
    return {"message": "Document deleted successfully"}

# Admin routes for verification

@admin_router.get("/pending", response_model=List[DoctorVerificationResponse])
async def get_pending_verifications(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get all doctors pending verification"""
    service = DoctorDocumentService(db)
    doctors = service.get_pending_verifications()
    return doctors

@admin_router.get("/statistics")
async def get_verification_statistics(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get verification statistics"""
    service = DoctorDocumentService(db)
    stats = service.get_verification_statistics()
    return stats

@admin_router.get("/doctor/{doctor_id}", response_model=DoctorVerificationResponse)
async def get_doctor_verification_details(
    doctor_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get doctor verification details with documents"""
    doctor = db.query(User).filter(User.id == doctor_id, User.user_type == "doctor").first()
    if not doctor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Doctor not found"
        )
    return doctor

@admin_router.put("/doctor/{doctor_id}/verify", response_model=DoctorVerificationResponse)
async def verify_doctor(
    doctor_id: int,
    verification_data: DoctorVerificationRequest,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Complete doctor verification process"""
    service = DoctorDocumentService(db)
    doctor = service.verify_doctor(doctor_id, verification_data, current_admin.id)
    return doctor

@admin_router.put("/document/{document_id}/verify", response_model=DoctorDocumentResponse)
async def verify_document(
    document_id: int,
    verification_data: DoctorDocumentUpdate,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Update document verification status"""
    service = DoctorDocumentService(db)
    document = service.update_document_verification(document_id, verification_data, current_admin.id)
    return document

@admin_router.get("/document/{document_id}/download")
async def admin_download_document(
    document_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Admin download doctor document"""
    service = DoctorDocumentService(db)
    document = service.get_document_by_id(document_id)
    
    if not document:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Document not found"
        )
    
    storage = get_storage()
    if not storage.exists(document.file_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="File not found on server"
        )

    return StreamingResponse(
        io.BytesIO(storage.read(document.file_path)),
        media_type=document.mime_type,
        headers={"Content-Disposition": f'attachment; filename="{document.document_name}"'}
    )
