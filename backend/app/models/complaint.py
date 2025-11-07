"""
Complaint model for handling user complaints and feedback
"""
from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import BaseModel

class Complaint(BaseModel):
    """Complaint model for user complaints and issues"""
    __tablename__ = "complaints"
    
    # Complainant information
    complainant_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    
    # Complaint details
    subject = Column(String(255), nullable=False)
    description = Column(Text, nullable=False)
    category = Column(String(50), nullable=False)  # technical, service, doctor, billing, other
    priority = Column(String(20), default="normal")  # low, normal, high, urgent
    
    # Target of complaint (optional - for doctor complaints)
    complained_about_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    
    # Status and resolution
    status = Column(String(20), default="open")  # open, in_progress, resolved, closed
    admin_response = Column(Text, nullable=True)
    resolved_by = Column(Integer, ForeignKey("users.id"), nullable=True)
    resolution_timestamp = Column(DateTime(timezone=True), nullable=True)
    
    # Additional information
    contact_email = Column(String(255), nullable=True)
    contact_phone = Column(String(20), nullable=True)
    attachment_path = Column(String(500), nullable=True)
    
    # Relationships
    complainant = relationship("User", back_populates="complaints_made", foreign_keys=[complainant_id])
    complained_about = relationship("User", back_populates="complaints_about", foreign_keys=[complained_about_id])
    
    def __repr__(self):
        return f"<Complaint(id={self.id}, subject='{self.subject}', status='{self.status}')>"
    
    @property
    def is_resolved(self):
        """Check if complaint is resolved"""
        return self.status in ["resolved", "closed"]
    
    @property
    def days_open(self):
        """Calculate days since complaint was opened"""
        if self.is_resolved and self.resolution_timestamp:
            delta = self.resolution_timestamp - self.created_at
        else:
            delta = func.now() - self.created_at
        return delta.days
    
    def resolve_complaint(self, admin_id: int, response: str):
        """Resolve the complaint"""
        self.status = "resolved"
        self.admin_response = response
        self.resolved_by = admin_id
        self.resolution_timestamp = func.now()
    
    def close_complaint(self):
        """Close the complaint"""
        self.status = "closed"
