"""
Prescription schemas for request/response validation
"""
from pydantic import BaseModel, validator
from typing import Optional, List, Dict, Any
from datetime import datetime

class MedicationSchema(BaseModel):
    """Medication schema"""
    name: str
    dosage: str
    frequency: str
    duration: str
    instructions: Optional[str] = None

class PrescriptionBase(BaseModel):
    """Base prescription schema"""
    diagnosis: str
    instructions: Optional[str] = None
    lifestyle_recommendations: Optional[str] = None
    dietary_restrictions: Optional[str] = None
    exercise_guidelines: Optional[str] = None
    doctor_notes: Optional[str] = None
    emergency_instructions: Optional[str] = None
    follow_up_date: Optional[datetime] = None

class PrescriptionCreate(PrescriptionBase):
    """Prescription creation schema"""
    patient_id: int
    ecg_record_id: Optional[int] = None
    medications: Optional[List[MedicationSchema]] = []

class PrescriptionResponse(PrescriptionBase):
    """Prescription response schema"""
    id: int
    patient_id: int
    doctor_id: int
    ecg_record_id: Optional[int] = None
    medications: Optional[List[Dict[str, Any]]] = []
    status: str
    valid_until: Optional[datetime] = None
    signature_path: Optional[str] = None
    is_signed: bool
    created_at: datetime
    
    class Config:
        from_attributes = True

class PrescriptionUpdateRequest(BaseModel):
    """Prescription update request schema"""
    diagnosis: Optional[str] = None
    instructions: Optional[str] = None
    lifestyle_recommendations: Optional[str] = None
    dietary_restrictions: Optional[str] = None
    exercise_guidelines: Optional[str] = None
    doctor_notes: Optional[str] = None
    emergency_instructions: Optional[str] = None
    follow_up_date: Optional[datetime] = None
    medications: Optional[List[MedicationSchema]] = None
    status: Optional[str] = None
    
    @validator('status')
    def validate_status(cls, v):
        if v and v not in ['active', 'completed', 'cancelled']:
            raise ValueError('Status must be active, completed, or cancelled')
        return v

class PrescriptionListResponse(BaseModel):
    """Prescription list response schema"""
    prescriptions: List[PrescriptionResponse]
    total: int
    page: int
    pages: int
    per_page: int

class PrescriptionStatsResponse(BaseModel):
    """Prescription statistics response schema"""
    total_prescriptions: int
    active_prescriptions: int
    completed_prescriptions: int
    prescriptions_this_month: int
    common_medications: List[Dict[str, Any]]
