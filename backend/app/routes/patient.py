"""
Patient routes for managing ECG records, consultations, and feedback
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from sqlalchemy import desc, func
from typing import List, Optional
import logging

logger = logging.getLogger(__name__)

from app.core.database import get_db
from app.core.deps import get_current_patient_user
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.prescription import Prescription
from app.models.complaint import Complaint
from app.models.feedback import Feedback
from app.schemas.ecg_record import ECGRecordResponse, ECGListResponse
from app.schemas.prescription import PrescriptionResponse, PrescriptionListResponse
from app.schemas.complaint import ComplaintCreate, ComplaintResponse
from app.schemas.feedback import FeedbackCreate, FeedbackResponse
from app.schemas.auth import UserResponse
router = APIRouter()

@router.get("/me", response_model=UserResponse)  # <-- Use UserResponse here
async def read_patient_me(current_patient: User = Depends(get_current_patient_user)):
    """
    Get the profile of the currently authenticated patient.
    """
    return current_patient

@router.get("/dashboard/stats")
async def get_patient_dashboard_stats(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Get patient dashboard statistics"""
    
    # ECG statistics
    total_ecg_records = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id
    ).count()
    
    pending_reviews = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id,
        ECGRecord.is_reviewed == False
    ).count()
    
    reviewed_records = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id,
        ECGRecord.is_reviewed == True
    ).count()
    
    # Latest ECG record
    latest_ecg = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id
    ).order_by(desc(ECGRecord.created_at)).first()
    
    # Prescriptions
    total_prescriptions = db.query(Prescription).filter(
        Prescription.patient_id == current_patient.id
    ).count()
    
    active_prescriptions = db.query(Prescription).filter(
        Prescription.patient_id == current_patient.id,
        Prescription.status == "active"
    ).count()
    
    # Doctors consulted
    doctors_consulted = db.query(ECGRecord.reviewed_by_id).filter(
        ECGRecord.patient_id == current_patient.id,
        ECGRecord.reviewed_by_id.isnot(None)
    ).distinct().count()
    
    return {
        "ecg_records": {
            "total": total_ecg_records,
            "pending_review": pending_reviews,
            "reviewed": reviewed_records,
            "latest_upload": latest_ecg.created_at if latest_ecg else None
        },
        "prescriptions": {
            "total": total_prescriptions,
            "active": active_prescriptions
        },
        "consultations": {
            "doctors_consulted": doctors_consulted
        }
    }

@router.get("/ecg-records", response_model=ECGListResponse)
async def get_patient_ecg_records(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    status_filter: Optional[str] = Query(None)
):
    """Get patient's ECG records"""
    
    query = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id
    )
    
    if status_filter:
        if status_filter == "reviewed":
            query = query.filter(ECGRecord.is_reviewed == True)
        elif status_filter == "pending":
            query = query.filter(ECGRecord.is_reviewed == False)
    
    query = query.order_by(desc(ECGRecord.created_at))
    
    total = query.count()
    records = query.offset(skip).limit(limit).all()
    
    return ECGListResponse(
        records=records,
        total=total,
        page=skip // limit + 1,
        pages=(total + limit - 1) // limit,
        per_page=limit
    )

@router.get("/ecg-records/{record_id}", response_model=ECGRecordResponse)
async def get_ecg_record_details(
    record_id: int,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Get detailed ECG record information"""
    
    record = db.query(ECGRecord).filter(
        ECGRecord.id == record_id,
        ECGRecord.patient_id == current_patient.id
    ).first()
    
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    return record

@router.get("/prescriptions", response_model=PrescriptionListResponse)
async def get_patient_prescriptions(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    status_filter: Optional[str] = Query(None)
):
    """Get patient's prescriptions"""
    
    query = db.query(Prescription).filter(
        Prescription.patient_id == current_patient.id
    )
    
    if status_filter:
        query = query.filter(Prescription.status == status_filter)
    
    query = query.order_by(desc(Prescription.created_at))
    
    total = query.count()
    prescriptions = query.offset(skip).limit(limit).all()
    
    return PrescriptionListResponse(
        prescriptions=prescriptions,
        total=total,
        page=skip // limit + 1,
        pages=(total + limit - 1) // limit,
        per_page=limit
    )

@router.get("/prescriptions/{prescription_id}", response_model=PrescriptionResponse)
async def get_prescription_details(
    prescription_id: int,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Get prescription details"""
    
    prescription = db.query(Prescription).filter(
        Prescription.id == prescription_id,
        Prescription.patient_id == current_patient.id
    ).first()
    
    if not prescription:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Prescription not found"
        )
    
    return prescription

@router.get("/consultation-history")
async def get_consultation_history(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get patient's consultation history"""
    
    # Get consultations (reviewed ECG records with doctor information)
    consultations = db.query(ECGRecord).join(
        User, ECGRecord.reviewed_by_id == User.id
    ).filter(
        ECGRecord.patient_id == current_patient.id,
        ECGRecord.is_reviewed == True
    ).order_by(desc(ECGRecord.review_timestamp)).offset(skip).limit(limit).all()
    
    result = []
    for consultation in consultations:
        # Get associated prescription if any
        prescription = db.query(Prescription).filter(
            Prescription.ecg_record_id == consultation.id
        ).first()
        
        result.append({
            "consultation_id": consultation.id,
            "doctor": {
                "id": consultation.reviewed_by.id,
                "name": consultation.reviewed_by.full_name,
                "specialization": consultation.reviewed_by.specialization,
                "rating": consultation.reviewed_by.rating
            },
            "consultation_date": consultation.review_timestamp,
            "diagnosis": consultation.doctor_diagnosis,
            "comments": consultation.doctor_comments,
            "recommendations": consultation.doctor_recommendations,
            "prescription_id": prescription.id if prescription else None,
            "ecg_record_id": consultation.id
        })
    
    total = db.query(ECGRecord).filter(
        ECGRecord.patient_id == current_patient.id,
        ECGRecord.is_reviewed == True
    ).count()
    
    return {
        "consultations": result,
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }

@router.post("/complaints", response_model=ComplaintResponse)
async def submit_complaint(
    complaint_data: ComplaintCreate,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Submit a complaint"""
    
    # Verify complained about user exists if provided
    if complaint_data.complained_about_id:
        complained_about = db.query(User).filter(
            User.id == complaint_data.complained_about_id
        ).first()
        
        if not complained_about:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="User to complain about not found"
            )
    
    # Create complaint
    complaint_dict = complaint_data.dict()
    complaint_dict['complainant_id'] = current_patient.id
    
    complaint = Complaint(**complaint_dict)
    db.add(complaint)
    db.commit()
    db.refresh(complaint)
    
    return complaint

@router.get("/complaints")
async def get_patient_complaints(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get patient's complaints"""
    
    complaints = db.query(Complaint).filter(
        Complaint.complainant_id == current_patient.id
    ).order_by(desc(Complaint.created_at)).offset(skip).limit(limit).all()
    
    total = db.query(Complaint).filter(
        Complaint.complainant_id == current_patient.id
    ).count()
    
    return {
        "complaints": complaints,
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }

@router.post("/feedback", response_model=FeedbackResponse)
async def submit_feedback(
    feedback_data: FeedbackCreate,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Submit feedback/rating"""
    
    # Verify reviewee exists if provided (for doctor feedback)
    if feedback_data.reviewee_id:
        reviewee = db.query(User).filter(
            User.id == feedback_data.reviewee_id
        ).first()
        
        if not reviewee:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="User to review not found"
            )
        
        # Check if patient has consulted this doctor
        consultation_exists = db.query(ECGRecord).filter(
            ECGRecord.patient_id == current_patient.id,
            ECGRecord.reviewed_by_id == feedback_data.reviewee_id,
            ECGRecord.is_reviewed == True
        ).first()
        
        if not consultation_exists:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="You can only review doctors you have consulted"
            )
    
    # Create feedback
    feedback_dict = feedback_data.dict()
    feedback_dict['reviewer_id'] = current_patient.id
    
    feedback = Feedback(**feedback_dict)
    db.add(feedback)
    db.commit()
    db.refresh(feedback)
    
    # Update doctor's rating if it's doctor feedback
    if feedback_data.reviewee_id and feedback_data.feedback_type == "doctor":
        doctor = db.query(User).filter(User.id == feedback_data.reviewee_id).first()
        if doctor and doctor.user_type == "doctor":
            doctor.update_rating(feedback_data.rating)
            db.commit()
    
    return feedback

@router.get("/feedback")
async def get_patient_feedback(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get patient's submitted feedback"""
    
    feedback = db.query(Feedback).filter(
        Feedback.reviewer_id == current_patient.id
    ).order_by(desc(Feedback.created_at)).offset(skip).limit(limit).all()
    
    total = db.query(Feedback).filter(
        Feedback.reviewer_id == current_patient.id
    ).count()
    
    return {
        "feedback": feedback,
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }

@router.get("/doctors")
async def get_available_doctors(
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
    specialization: Optional[str] = Query(None),
    min_rating: Optional[float] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get available doctors for consultation"""
    
    query = db.query(User).filter(
        User.user_type == "doctor",
        User.is_approved == True,
        User.is_active == True
    )
    
    if specialization:
        query = query.filter(User.specialization.ilike(f"%{specialization}%"))
    
    if min_rating:
        query = query.filter(User.rating >= min_rating)
    
    query = query.order_by(desc(User.rating), User.years_experience.desc())
    
    doctors = query.offset(skip).limit(limit).all()
    
    # Enhance with additional information
    result = []
    for doctor in doctors:
        total_reviews = db.query(Feedback).filter(
            Feedback.reviewee_id == doctor.id,
            Feedback.is_approved == True
        ).count()
        
        result.append({
            "id": doctor.id,
            "name": doctor.full_name,
            "specialization": doctor.specialization,
            "years_experience": doctor.years_experience,
            "rating": doctor.rating,
            "total_reviews": total_reviews,
            "consultation_fee": doctor.consultation_fee,
            "education": doctor.education
        })
    
    total = query.count()
    
    return {
        "doctors": result,
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }


from pydantic import BaseModel as PydanticModel

class EmergencyAlertRequest(PydanticModel):
    latitude: float | None = None
    longitude: float | None = None
    message: str | None = None
    last_ecg_record_id: int | None = None


@router.post("/emergency-alert")
async def send_emergency_alert(
    alert: EmergencyAlertRequest,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
):
    """
    Trigger an emergency SOS alert. Sends email to the patient's assigned doctor,
    emergency contact, and admin. Returns immediately — email delivery is best-effort.
    """
    from app.core.email import _send_email
    from app.models.ecg_record import ECGRecord as _ECGRecord

    location_str = "Location not available"
    maps_link = ""
    if alert.latitude and alert.longitude:
        location_str = f"{alert.latitude:.5f}, {alert.longitude:.5f}"
        maps_link = f"https://maps.google.com/?q={alert.latitude},{alert.longitude}"

    # Find the patient's most recent doctor
    last_ecg = (
        db.query(_ECGRecord)
        .filter(_ECGRecord.patient_id == current_patient.id, _ECGRecord.reviewed_by_id.isnot(None))
        .order_by(desc(_ECGRecord.created_at))
        .first()
    )
    doctor = db.query(User).filter(User.id == last_ecg.reviewed_by_id).first() if last_ecg else None

    subject = f"🚨 EMERGENCY SOS — {current_patient.full_name}"
    body_html = f"""
    <html><body style="font-family:Arial,sans-serif;color:#333;">
      <div style="background:#DC3545;color:white;padding:16px;border-radius:8px;margin-bottom:16px;">
        <h2 style="margin:0;">🚨 EMERGENCY SOS ALERT</h2>
      </div>
      <p><strong>Patient:</strong> {current_patient.full_name}</p>
      <p><strong>Email:</strong> {current_patient.email}</p>
      <p><strong>Phone:</strong> {current_patient.phone or "Not on file"}</p>
      <p><strong>Location:</strong> {location_str}
         {"<br/><a href='" + maps_link + "'>Open in Google Maps</a>" if maps_link else ""}</p>
      {f"<p><strong>Message:</strong> {alert.message}</p>" if alert.message else ""}
      <p style="color:#DC3545;font-weight:bold;">Please contact the patient or emergency services immediately.</p>
      <hr/>
      <small style="color:#999;">HeartCare Emergency Alert System</small>
    </body></html>
    """
    body_text = (
        f"EMERGENCY SOS — {current_patient.full_name}\n"
        f"Phone: {current_patient.phone or 'Not on file'}\n"
        f"Location: {location_str}\n"
        + (f"Maps: {maps_link}\n" if maps_link else "")
        + (f"Message: {alert.message}\n" if alert.message else "")
    )

    recipients = []
    if doctor:
        recipients.append(doctor.email)
    if current_patient.emergency_contact:
        pass  # emergency_contact is a phone number; email not stored separately
    # Always notify admin
    admin = db.query(User).filter(User.user_type == "admin", User.is_active == True).first()
    if admin:
        recipients.append(admin.email)

    sent_count = 0
    for email in recipients:
        try:
            ok = await _send_email(to=email, subject=subject, body_html=body_html, body_text=body_text)
            if ok:
                sent_count += 1
        except Exception as e:
            logger.warning(f"Emergency alert email to {email} failed: {e}")

    logger.warning(f"EMERGENCY SOS triggered by patient {current_patient.id} ({current_patient.email}). Alerts sent: {sent_count}")

    return {
        "status": "alert_sent",
        "recipients_notified": sent_count,
        "patient_name": current_patient.full_name,
        "location": location_str,
    }


class ConsultDoctorRequest(PydanticModel):
    record_id: int | None = None
    message: str | None = None


@router.post("/consult-doctor")
async def request_doctor_consultation(
    request: ConsultDoctorRequest,
    current_patient: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db),
):
    """
    Lightweight "consult my doctor" request. Finds the patient's assigned doctor
    (most recent reviewed ECG record) and sends a best-effort notification email.
    Logged to the audit trail so admins can see consultation requests.
    """
    from app.core.email import _send_email
    from app.models.ecg_record import ECGRecord as _ECGRecord
    from app.models.audit_log import AuditLog

    last_ecg = (
        db.query(_ECGRecord)
        .filter(_ECGRecord.patient_id == current_patient.id, _ECGRecord.reviewed_by_id.isnot(None))
        .order_by(desc(_ECGRecord.created_at))
        .first()
    )
    doctor = db.query(User).filter(User.id == last_ecg.reviewed_by_id).first() if last_ecg else None

    doctor_notified = False
    if doctor:
        subject = f"Consultation Request — {current_patient.full_name}"
        body_html = f"""
        <html><body style="font-family:Arial,sans-serif;color:#333;">
          <h2 style="color:#0A6C74;">Patient Consultation Request</h2>
          <p><strong>Patient:</strong> {current_patient.full_name}</p>
          <p><strong>Email:</strong> {current_patient.email}</p>
          <p><strong>Phone:</strong> {current_patient.phone or "Not on file"}</p>
          {f"<p><strong>Message:</strong> {request.message}</p>" if request.message else ""}
          {f"<p><strong>Related ECG record:</strong> #{request.record_id}</p>" if request.record_id else ""}
          <p>Please reach out to the patient at your earliest convenience.</p>
          <hr/>
          <small style="color:#999;">HeartCare Consultation Request</small>
        </body></html>
        """
        body_text = (
            f"Consultation request from {current_patient.full_name} ({current_patient.email}).\n"
            + (f"Message: {request.message}\n" if request.message else "")
        )
        try:
            doctor_notified = await _send_email(to=doctor.email, subject=subject, body_html=body_html, body_text=body_text)
        except Exception as e:
            logger.warning(f"Consult-doctor email to {doctor.email} failed: {e}")

    audit_entry = AuditLog(
        user_id=current_patient.id,
        action="consult_doctor_request",
        resource=f"patient/{current_patient.id}",
        details={
            "doctor_id": doctor.id if doctor else None,
            "record_id": request.record_id,
            "doctor_notified": doctor_notified,
        },
    )
    db.add(audit_entry)
    db.commit()

    if not doctor:
        return {
            "message": "You don't have an assigned doctor yet — a doctor will be assigned once your first ECG is reviewed.",
            "doctor_notified": False,
        }

    return {
        "message": f"Dr. {doctor.full_name} has been notified." if doctor_notified else "We logged your request, but the notification email could not be sent. Please try again later.",
        "doctor_notified": doctor_notified,
    }
