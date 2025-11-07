"""
Schemas for doctor document management and verification
"""
from pydantic import BaseModel, ConfigDict
from typing import Optional, List
from datetime import datetime

class DoctorDocumentBase(BaseModel):
    document_type: str
    document_name: str
    is_primary: Optional[bool] = False

class DoctorDocumentCreate(DoctorDocumentBase):
    file_size: int
    mime_type: str

class DoctorDocumentUpdate(BaseModel):
    verification_status: Optional[str] = None
    verification_notes: Optional[str] = None
    is_primary: Optional[bool] = None

class DoctorDocumentResponse(DoctorDocumentBase):
    model_config = ConfigDict(from_attributes=True)
    
    id: int
    doctor_id: int
    file_path: str
    file_size: int
    mime_type: str
    verification_status: str
    verification_notes: Optional[str] = None
    verified_by: Optional[int] = None
    verified_at: Optional[datetime] = None
    uploaded_at: datetime
    updated_at: datetime
    file_name_display: str
    is_approved: bool
    is_rejected: bool
    is_pending: bool

class DoctorVerificationRequest(BaseModel):
    verification_status: str  # approved, rejected
    verification_notes: Optional[str] = None
    rejection_reason: Optional[str] = None

class DoctorVerificationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    
    id: int
    full_name: str
    email: str
    specialization: Optional[str] = None
    license_number: Optional[str] = None
    years_experience: Optional[int] = None
    education: Optional[str] = None
    verification_status: str
    verification_notes: Optional[str] = None
    verified_by: Optional[int] = None
    verified_at: Optional[datetime] = None
    rejection_reason: Optional[str] = None
    documents: List[DoctorDocumentResponse] = []
    created_at: datetime

class DoctorDocumentListResponse(BaseModel):
    documents: List[DoctorDocumentResponse]
    total_count: int
    pending_count: int
    approved_count: int
    rejected_count: int
