from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from app.core.database import get_db
from app.core.deps import get_current_doctor_user
from app.models.ecg_record import ECGRecord
from app.models.prescription import Prescription
from app.schemas.ecg_record import ECGRecordResponse, ECGListResponse
from app.schemas.prescription import PrescriptionCreate, PrescriptionResponse

router = APIRouter(prefix="/doctor", tags=["Doctor"])
@router.get("/doctor/patients", dependencies=[Depends(role_required("doctor"))])
async def list_assigned_patients(current_user: User = Depends(get_current_user)):
    return await doctor_service.get_assigned_patients(current_user.id)

@router.get("/doctor/reports/{patient_id}", dependencies=[Depends(role_required("doctor"))])
async def view_patient_reports(patient_id: int):
    return await report_service.get_reports_for_patient(patient_id)

@router.post("/doctor/validate/{report_id}", dependencies=[Depends(role_required("doctor"))])
async def validate_report(report_id: int, data: dict):
    return await report_service.validate_report(report_id, data)

@router.get("/dashboard/stats")
async def get_doctor_dashboard_stats(
    current_doctor = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get doctor's dashboard stats"""
    reviewed_records = db.query(ECGRecord).filter(
        ECGRecord.reviewed_by_id == current_doctor.id
    ).count()
    prescriptions_issued = db.query(Prescription).filter(
        Prescription.doctor_id == current_doctor.id
    ).count()
    
    return {
        "doctor_name": current_doctor.full_name,
        "reviewed_records": reviewed_records,
        "prescriptions_issued": prescriptions_issued
    }

@router.post("/prescriptions", response_model=PrescriptionResponse)
async def create_prescription(
    prescription: PrescriptionCreate,
    current_doctor = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Create prescription for patient"""
    db_prescription = Prescription(
        doctor_id=current_doctor.id,
        patient_id=prescription.patient_id,
        diagnosis=prescription.diagnosis,
        medications=prescription.medications,
        status="active"
    )
    db.add(db_prescription)
    db.commit()
    db.refresh(db_prescription)
    return db_prescription
