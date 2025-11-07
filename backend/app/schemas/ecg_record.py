"""
ECG Record schemas for request/response validation
"""
from pydantic import BaseModel, validator
from typing import Optional, Dict, Any, List
from datetime import datetime

class ECGRecordBase(BaseModel):
    """Base ECG record schema"""
    symptoms: Optional[str] = None
    patient_notes: Optional[str] = None
    priority_level: Optional[str] = "normal"
    
    @validator('priority_level')
    def validate_priority(cls, v):
        if v not in ['low', 'normal', 'high', 'urgent']:
            raise ValueError('Priority must be low, normal, high, or urgent')
        return v

class ECGRecordCreate(ECGRecordBase):
    """ECG record creation schema"""
    pass

class ECGRecordResponse(ECGRecordBase):
    """ECG record response schema"""
    id: int
    patient_id: int
    original_filename: str
    file_path: str
    upload_timestamp: datetime
    
    # ML Analysis Results
    ai_prediction: Optional[str] = None
    confidence_score: Optional[float] = None
    analysis_details: Optional[Dict[str, Any]] = None
    processing_time: Optional[float] = None
    
    # Doctor Review
    reviewed_by_id: Optional[int] = None
    doctor_diagnosis: Optional[str] = None
    doctor_comments: Optional[str] = None
    doctor_recommendations: Optional[str] = None
    review_timestamp: Optional[datetime] = None
    is_reviewed: bool = False
    
    # Report Status
    report_status: str
    report_path: Optional[str] = None
    
    # Priority and Urgency
    requires_immediate_attention: bool = False
    
    class Config:
        from_attributes = True

class ECGAnalysisResult(BaseModel):
    """ECG analysis result schema"""
    prediction: str
    confidence: float
    details: Dict[str, Any]
    processing_time: float
    recommendations: List[str]

class DoctorReviewRequest(BaseModel):
    """Doctor review request schema"""
    diagnosis: str
    comments: Optional[str] = None
    recommendations: Optional[str] = None
    requires_immediate_attention: Optional[bool] = False
    priority_level: Optional[str] = None
    
    @validator('priority_level')
    def validate_priority(cls, v):
        if v and v not in ['low', 'normal', 'high', 'urgent']:
            raise ValueError('Priority must be low, normal, high, or urgent')
        return v

class ECGReportRequest(BaseModel):
    """ECG report generation request schema"""
    include_ai_analysis: bool = True
    include_doctor_review: bool = True
    include_recommendations: bool = True
    format: str = "pdf"
    # Optional patient information overrides for report customization
    patient_name_override: Optional[str] = None
    age_override: Optional[int] = None
    gender_override: Optional[str] = None  # male, female, other
    report_date: Optional[str] = None  # ISO date string preferred
    additional_info: Optional[str] = None
    enhanced: Optional[bool] = False
    
    @validator('format')
    def validate_format(cls, v):
        if v not in ['pdf', 'html']:
            raise ValueError('Format must be pdf or html')
        return v
    
    @validator('gender_override')
    def validate_gender(cls, v):
        if v and v.lower() not in ['male', 'female', 'other']:
            raise ValueError('Gender must be male, female, or other')
        return v

class ECGListResponse(BaseModel):
    """ECG records list response schema"""
    records: List[ECGRecordResponse]
    total: int
    page: int
    pages: int
    per_page: int

class ECGStatsResponse(BaseModel):
    """ECG statistics response schema"""
    total_records: int
    pending_review: int
    reviewed_records: int
    abnormal_findings: int
    urgent_cases: int
    average_processing_time: float
