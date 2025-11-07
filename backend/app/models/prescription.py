"""
Prescription model for doctor prescriptions and recommendations
"""
from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, ForeignKey, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import BaseModel

class Prescription(BaseModel):
    """Prescription model for doctor prescriptions"""
    __tablename__ = "prescriptions"
    
    # Patient and doctor information
    patient_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    doctor_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    
    # Related ECG record
    ecg_record_id = Column(Integer, ForeignKey("ecg_records.id"), nullable=True)
    
    # Prescription details
    diagnosis = Column(Text, nullable=False)
    medications = Column(JSON, nullable=True)  # List of medications with dosage
    instructions = Column(Text, nullable=True)
    follow_up_date = Column(DateTime(timezone=True), nullable=True)
    
    # Lifestyle recommendations
    lifestyle_recommendations = Column(Text, nullable=True)
    dietary_restrictions = Column(Text, nullable=True)
    exercise_guidelines = Column(Text, nullable=True)
    
    # Additional notes
    doctor_notes = Column(Text, nullable=True)
    emergency_instructions = Column(Text, nullable=True)
    
    # Status and validity
    status = Column(String(20), default="active")  # active, completed, cancelled
    valid_until = Column(DateTime(timezone=True), nullable=True)
    
    # Digital signature
    signature_path = Column(String(500), nullable=True)
    is_signed = Column(Boolean, default=False)
    
    # Relationships
    patient = relationship("User", foreign_keys=[patient_id])
    doctor = relationship("User", back_populates="prescriptions", foreign_keys=[doctor_id])
    ecg_record = relationship("ECGRecord", back_populates="prescriptions")
    
    def __repr__(self):
        return f"<Prescription(id={self.id}, patient_id={self.patient_id}, doctor_id={self.doctor_id})>"
    
    @property
    def is_valid(self):
        """Check if prescription is still valid"""
        if self.valid_until:
            return func.now() < self.valid_until
        return self.status == "active"
    
    @property
    def medication_summary(self):
        """Get summary of prescribed medications"""
        if not self.medications:
            return "No medications prescribed"
        
        if isinstance(self.medications, str):
            return self.medications
        
        if isinstance(self.medications, list):
            return ", ".join([med.get("name", "Unknown") for med in self.medications])
        
        return "Medications prescribed"
    
    def add_medication(self, name: str, dosage: str, frequency: str, duration: str, instructions: str = None):
        """Add medication to prescription"""
        medication = {
            "name": name,
            "dosage": dosage,
            "frequency": frequency,
            "duration": duration,
            "instructions": instructions
        }
        
        if not self.medications:
            self.medications = []
        
        if isinstance(self.medications, list):
            self.medications.append(medication)
        else:
            self.medications = [medication]
    
    def sign_prescription(self, signature_path: str):
        """Sign the prescription"""
        self.signature_path = signature_path
        self.is_signed = True
