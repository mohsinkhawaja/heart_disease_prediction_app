"""
ECG Record model for storing ECG analysis data
"""
from sqlalchemy import Column, Integer, String, Text, DateTime, Float, Boolean, ForeignKey, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import BaseModel

class ECGRecord(BaseModel):
    """ECG record model for storing ECG analysis results"""
    __tablename__ = "ecg_records"
    
    # Patient information
    patient_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    
    # ECG File information
    original_filename = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    file_size = Column(Integer, nullable=True)
    upload_timestamp = Column(DateTime(timezone=True), server_default=func.now())
    
    # ML Analysis Results
    ai_prediction = Column(String(100), nullable=True)  # Normal, Abnormal, etc.
    confidence_score = Column(Float, nullable=True)
    analysis_details = Column(JSON, nullable=True)  # Detailed ML results
    processing_time = Column(Float, nullable=True)  # Time taken for analysis
    
    # Doctor Review
    reviewed_by_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    doctor_diagnosis = Column(Text, nullable=True)
    doctor_comments = Column(Text, nullable=True)
    doctor_recommendations = Column(Text, nullable=True)
    review_timestamp = Column(DateTime(timezone=True), nullable=True)
    is_reviewed = Column(Boolean, default=False)
    
    # Report Status
    report_status = Column(String(20), default="pending")  # pending, reviewed, final
    report_path = Column(String(500), nullable=True)  # Path to generated PDF report
    
    # Clinical Information
    symptoms = Column(Text, nullable=True)
    vital_signs = Column(JSON, nullable=True)  # Blood pressure, heart rate, etc.
    patient_notes = Column(Text, nullable=True)
    
    # Priority and Urgency
    priority_level = Column(String(20), default="normal")  # low, normal, high, urgent
    requires_immediate_attention = Column(Boolean, default=False)
    record_type = Column(String(30), default="image")  # image, signal, heart_sound
    
    # Relationships
    patient = relationship("User", back_populates="ecg_records", foreign_keys=[patient_id])
    reviewed_by = relationship("User", back_populates="reviewed_records", foreign_keys=[reviewed_by_id])
    prescriptions = relationship("Prescription", back_populates="ecg_record")
    
    def __repr__(self):
        return f"<ECGRecord(id={self.id}, patient_id={self.patient_id}, status='{self.report_status}')>"
    
    @property
    def is_abnormal(self):
        """Check if ECG shows abnormal results"""
        return self.ai_prediction and "abnormal" in self.ai_prediction.lower()
    
    @property
    def needs_doctor_review(self):
        """Check if ECG needs doctor review"""
        return not self.is_reviewed or self.is_abnormal or self.requires_immediate_attention
    
    @property
    def analysis_summary(self):
        """Get analysis summary for display"""
        if self.is_reviewed and self.doctor_diagnosis:
            return self.doctor_diagnosis
        elif self.ai_prediction:
            return f"AI Analysis: {self.ai_prediction} (Confidence: {self.confidence_score:.2f})"
        else:
            return "Analysis pending"
    
    def mark_as_reviewed(self, doctor_id: int, diagnosis: str, comments: str = None, recommendations: str = None):
        """Mark record as reviewed by doctor"""
        self.reviewed_by_id = doctor_id
        self.doctor_diagnosis = diagnosis
        self.doctor_comments = comments
        self.doctor_recommendations = recommendations
        self.is_reviewed = True
        self.review_timestamp = func.now()
        self.report_status = "reviewed"
    
    def calculate_risk_score(self):
        """Calculate risk score based on analysis"""
        risk_score = 0
        
        if self.confidence_score:
            if self.is_abnormal:
                risk_score += self.confidence_score * 100
            else:
                risk_score += (1 - self.confidence_score) * 50
        
        if self.requires_immediate_attention:
            risk_score += 50
            
        if self.priority_level == "urgent":
            risk_score += 30
        elif self.priority_level == "high":
            risk_score += 20
            
        return min(risk_score, 100)  # Cap at 100
