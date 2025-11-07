"""
Complaint schemas for request/response validation
"""
from pydantic import BaseModel, validator
from typing import Optional
from datetime import datetime

class ComplaintBase(BaseModel):
    """Base complaint schema"""
    subject: str
    description: str
    category: str
    priority: Optional[str] = "normal"
    
    @validator('category')
    def validate_category(cls, v):
        valid_categories = ['technical', 'service', 'doctor', 'billing', 'other']
        if v not in valid_categories:
            raise ValueError(f'Category must be one of: {", ".join(valid_categories)}')
        return v
    
    @validator('priority')
    def validate_priority(cls, v):
        if v not in ['low', 'normal', 'high', 'urgent']:
            raise ValueError('Priority must be low, normal, high, or urgent')
        return v

class ComplaintCreate(ComplaintBase):
    """Complaint creation schema"""
    complained_about_id: Optional[int] = None
    contact_email: Optional[str] = None
    contact_phone: Optional[str] = None

class ComplaintResponse(ComplaintBase):
    """Complaint response schema"""
    id: int
    complainant_id: int
    complained_about_id: Optional[int] = None
    status: str
    admin_response: Optional[str] = None
    resolved_by: Optional[int] = None
    resolution_timestamp: Optional[datetime] = None
    created_at: datetime
    contact_email: Optional[str] = None
    contact_phone: Optional[str] = None
    
    class Config:
        from_attributes = True

class ComplaintUpdateRequest(BaseModel):
    """Complaint update request schema"""
    status: Optional[str] = None
    admin_response: Optional[str] = None
    
    @validator('status')
    def validate_status(cls, v):
        if v and v not in ['open', 'in_progress', 'resolved', 'closed']:
            raise ValueError('Status must be open, in_progress, resolved, or closed')
        return v

class ComplaintListResponse(BaseModel):
    """Complaint list response schema"""
    complaints: list[ComplaintResponse]
    total: int
    page: int
    pages: int
    per_page: int

class ComplaintStatsResponse(BaseModel):
    """Complaint statistics response schema"""
    total_complaints: int
    open_complaints: int
    resolved_complaints: int
    avg_resolution_time: float
    complaints_by_category: dict
