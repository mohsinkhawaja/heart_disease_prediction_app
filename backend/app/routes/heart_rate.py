"""
Heart Rate routes — save and retrieve PPG camera-based heart rate measurements.
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from sqlalchemy import desc
from typing import Optional
from datetime import datetime
from pydantic import BaseModel as PydanticModel, Field

from app.core.database import get_db
from app.core.deps import get_current_active_user
from app.models.user import User
from app.models.heart_rate import HeartRateRecord

router = APIRouter(tags=["Heart Rate"])


class HeartRateSaveRequest(PydanticModel):
    bpm: float = Field(..., ge=20, le=300, description="Beats per minute")
    hrv_ms: Optional[float] = Field(None, ge=0, description="Heart Rate Variability in ms")
    measurement_duration_s: int = Field(30, ge=10, le=120)
    rhythm_status: str = Field("normal", pattern="^(normal|irregular|bradycardia|tachycardia)$")
    is_irregular: bool = False
    notes: Optional[str] = Field(None, max_length=500)


class HeartRateResponse(PydanticModel):
    id: int
    patient_id: int
    bpm: float
    hrv_ms: Optional[float]
    measurement_duration_s: int
    rhythm_status: str
    is_irregular: bool
    notes: Optional[str]
    measured_at: datetime

    class Config:
        from_attributes = True


@router.post("/save", response_model=HeartRateResponse, status_code=status.HTTP_201_CREATED)
async def save_heart_rate(
    data: HeartRateSaveRequest,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Save a heart rate measurement from the camera PPG monitor."""
    record = HeartRateRecord(
        patient_id=current_user.id,
        bpm=data.bpm,
        hrv_ms=data.hrv_ms,
        measurement_duration_s=data.measurement_duration_s,
        rhythm_status=data.rhythm_status,
        is_irregular=data.is_irregular,
        notes=data.notes,
    )
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


@router.get("/history", response_model=list[HeartRateResponse])
async def get_heart_rate_history(
    skip: int = Query(0, ge=0),
    limit: int = Query(30, ge=1, le=100),
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Get the authenticated user's heart rate measurement history."""
    records = (
        db.query(HeartRateRecord)
        .filter(HeartRateRecord.patient_id == current_user.id)
        .order_by(desc(HeartRateRecord.measured_at))
        .offset(skip)
        .limit(limit)
        .all()
    )
    return records


@router.get("/latest", response_model=Optional[HeartRateResponse])
async def get_latest_heart_rate(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Get the most recent heart rate measurement."""
    record = (
        db.query(HeartRateRecord)
        .filter(HeartRateRecord.patient_id == current_user.id)
        .order_by(desc(HeartRateRecord.measured_at))
        .first()
    )
    return record


@router.get("/stats")
async def get_heart_rate_stats(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Get summary stats: average BPM, resting BPM, irregular reading count."""
    from sqlalchemy import func as sqlfunc

    records = (
        db.query(HeartRateRecord)
        .filter(HeartRateRecord.patient_id == current_user.id)
        .all()
    )

    if not records:
        return {"total_readings": 0, "avg_bpm": None, "min_bpm": None, "max_bpm": None, "irregular_count": 0}

    bpms = [r.bpm for r in records]
    avg_bpm = sum(bpms) / len(bpms)
    irregular_count = sum(1 for r in records if r.is_irregular)

    return {
        "total_readings": len(records),
        "avg_bpm": round(avg_bpm, 1),
        "min_bpm": round(min(bpms), 1),
        "max_bpm": round(max(bpms), 1),
        "irregular_count": irregular_count,
        "resting_bpm": round(min(bpms), 1),
    }


@router.delete("/{record_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_heart_rate_record(
    record_id: int,
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    """Delete a heart rate record (patient can only delete their own)."""
    record = db.query(HeartRateRecord).filter(
        HeartRateRecord.id == record_id,
        HeartRateRecord.patient_id == current_user.id,
    ).first()
    if not record:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Record not found")
    db.delete(record)
    db.commit()