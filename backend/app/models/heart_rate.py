"""
HeartRateRecord model — stores PPG camera-based heart rate measurements.
"""
from sqlalchemy import Column, Integer, Float, String, DateTime, ForeignKey, Boolean
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import BaseModel


class HeartRateRecord(BaseModel):
    __tablename__ = "heart_rate_records"

    patient_id = Column(Integer, ForeignKey("users.id"), nullable=False)

    # Measurement results
    bpm = Column(Float, nullable=False)
    hrv_ms = Column(Float, nullable=True)          # Heart Rate Variability in ms
    measurement_duration_s = Column(Integer, default=30)

    # Rhythm classification
    rhythm_status = Column(String(30), default="normal")  # normal | irregular | bradycardia | tachycardia
    is_irregular = Column(Boolean, default=False)

    # Context
    notes = Column(String(500), nullable=True)
    measured_at = Column(DateTime(timezone=True), server_default=func.now())

    patient = relationship("User", foreign_keys=[patient_id])