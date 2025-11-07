"""
Feedback schemas for request/response validation
"""
from pydantic import BaseModel, validator
from typing import Optional
from datetime import datetime

class FeedbackBase(BaseModel):
    """Base feedback schema"""
    rating: float
    title: Optional[str] = None
    review_text: Optional[str] = None
    feedback_type: str
    service_category: Optional[str] = None
    is_anonymous: Optional[bool] = False
    
    @validator('rating')
    def validate_rating(cls, v):
        if not (1.0 <= v <= 5.0):
            raise ValueError('Rating must be between 1.0 and 5.0')
        return v
    
    @validator('feedback_type')
    def validate_feedback_type(cls, v):
        if v not in ['doctor', 'app', 'service']:
            raise ValueError('Feedback type must be doctor, app, or service')
        return v

class FeedbackCreate(FeedbackBase):
    """Feedback creation schema"""
    reviewee_id: Optional[int] = None
    consultation_date: Optional[datetime] = None

class FeedbackResponse(FeedbackBase):
    """Feedback response schema"""
    id: int
    reviewer_id: int
    reviewee_id: Optional[int] = None
    consultation_date: Optional[datetime] = None
    is_approved: bool
    moderated_by: Optional[int] = None
    moderation_notes: Optional[str] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

class FeedbackModerationRequest(BaseModel):
    """Feedback moderation request schema"""
    is_approved: bool
    moderation_notes: Optional[str] = None

class FeedbackListResponse(BaseModel):
    """Feedback list response schema"""
    feedback: list[FeedbackResponse]
    total: int
    page: int
    pages: int
    per_page: int
    average_rating: float

class FeedbackStatsResponse(BaseModel):
    """Feedback statistics response schema"""
    total_feedback: int
    average_rating: float
    rating_distribution: dict
    feedback_by_type: dict
    recent_feedback: list[FeedbackResponse]
