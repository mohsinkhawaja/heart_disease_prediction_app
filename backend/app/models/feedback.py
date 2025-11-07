"""
Feedback model for ratings and reviews
"""
from sqlalchemy import Column, Integer, String,Boolean, Text, DateTime, Float, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import BaseModel

class Feedback(BaseModel):
    """Feedback model for user ratings and reviews"""
    __tablename__ = "feedback"
    
    # Reviewer information
    reviewer_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    
    # Target of feedback (doctor or system)
    reviewee_id = Column(Integer, ForeignKey("users.id"), nullable=True)  # For doctor reviews
    feedback_type = Column(String(20), nullable=False)  # doctor, app, service
    
    # Rating and review
    rating = Column(Float, nullable=False)  # 1.0 to 5.0
    title = Column(String(255), nullable=True)
    review_text = Column(Text, nullable=True)
    
    # Context information
    service_category = Column(String(50), nullable=True)  # consultation, diagnosis, app_experience
    consultation_date = Column(DateTime(timezone=True), nullable=True)
    
    # Moderation
    is_approved = Column(Boolean, default=True)
    is_anonymous = Column(Boolean, default=False)
    moderated_by = Column(Integer, ForeignKey("users.id"), nullable=True)
    moderation_notes = Column(Text, nullable=True)
    
    # Relationships
    reviewer = relationship("User", back_populates="feedback_given", foreign_keys=[reviewer_id])
    reviewee = relationship("User", back_populates="feedback_received", foreign_keys=[reviewee_id])
    
    def __repr__(self):
        return f"<Feedback(id={self.id}, rating={self.rating}, type='{self.feedback_type}')>"
    
    @property
    def rating_stars(self):
        """Get rating as stars display"""
        return "★" * int(self.rating) + "☆" * (5 - int(self.rating))
    
    @property
    def is_positive(self):
        """Check if feedback is positive (4+ stars)"""
        return self.rating >= 4.0
    
    @property
    def is_negative(self):
        """Check if feedback is negative (2 or less stars)"""
        return self.rating <= 2.0
    
    def moderate_feedback(self, admin_id: int, approved: bool, notes: str = None):
        """Moderate the feedback"""
        self.is_approved = approved
        self.moderated_by = admin_id
        self.moderation_notes = notes
