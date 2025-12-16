"""
Doctor routes for managing patients, ECG reviews, and prescriptions
"""
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import desc, func
from typing import List, Optional
from datetime import datetime, timedelta

from app.core.database import get_db
from app.core.deps import get_current_doctor_user
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.prescription import Prescription
from app.models.feedback import Feedback
from app.schemas.ecg_record import ECGRecordResponse, DoctorReviewRequest, ECGListResponse
from app.schemas.prescription import PrescriptionCreate, PrescriptionResponse, PrescriptionListResponse
from app.schemas.feedback import FeedbackResponse

router = APIRouter()

@router.get("/dashboard/stats")
async def get_doctor_dashboard_stats(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get doctor dashboard statistics"""
    
    # ECG statistics
    total_reviews = db.query(ECGRecord).filter(
        ECGRecord.reviewed_by_id == current_doctor.id
    ).count()
    
    pending_reviews = db.query(ECGRecord).filter(
        ECGRecord.is_reviewed == False
    ).count()
    
    urgent_cases = db.query(ECGRecord).filter(
        ECGRecord.priority_level == "urgent",
        ECGRecord.is_reviewed == False
    ).count()
    
    # Today's reviews
    today = datetime.utcnow().date()
    today_reviews = db.query(ECGRecord).filter(
        ECGRecord.reviewed_by_id == current_doctor.id,
        func.date(ECGRecord.review_timestamp) == today
    ).count()
    
    # Assigned patients
    assigned_patients = db.query(ECGRecord.patient_id).filter(
        ECGRecord.reviewed_by_id == current_doctor.id
    ).distinct().count()
    
    # Prescriptions
    total_prescriptions = db.query(Prescription).filter(
        Prescription.doctor_id == current_doctor.id
    ).count()
    
    # Feedback and rating
    avg_rating = db.query(func.avg(Feedback.rating)).filter(
        Feedback.reviewee_id == current_doctor.id,
        Feedback.is_approved == True
    ).scalar() or 0.0
    
    total_feedback = db.query(Feedback).filter(
        Feedback.reviewee_id == current_doctor.id,
        Feedback.is_approved == True
    ).count()
    
    return {
        "reviews": {
            "total": total_reviews,
            "pending": pending_reviews,
            "today": today_reviews,
            "urgent": urgent_cases
        },
        "patients": {
            "assigned": assigned_patients
        },
        "prescriptions": {
            "total": total_prescriptions
        },
        "rating": {
            "average": round(avg_rating, 2),
            "total_reviews": total_feedback
        }
    }

@router.get("/patients", response_model=List[dict])
async def get_assigned_patients(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100)
):
    """Get patients assigned to the doctor"""
    
    # Get unique patients who have ECG records reviewed by this doctor
    # Explicitly specify the join condition to avoid ambiguity
    patients_query = db.query(User).join(
        ECGRecord, 
        User.id == ECGRecord.patient_id
    ).filter(
        ECGRecord.reviewed_by_id == current_doctor.id,
        User.user_type == "patient"
    ).distinct()
    
    patients = patients_query.offset(skip).limit(limit).all()
    
    # Enhance with additional information
    result = []
    for patient in patients:
        # Get latest ECG record
        latest_ecg = db.query(ECGRecord).filter(
            ECGRecord.patient_id == patient.id,
            ECGRecord.reviewed_by_id == current_doctor.id
        ).order_by(desc(ECGRecord.review_timestamp)).first()
        
        # Count total ECG records
        total_ecgs = db.query(ECGRecord).filter(
            ECGRecord.patient_id == patient.id,
            ECGRecord.reviewed_by_id == current_doctor.id
        ).count()
        
        result.append({
            "id": patient.id,
            "full_name": patient.full_name,
            "email": patient.email,
            "age": patient.age,
            "gender": patient.gender,
            "phone": patient.phone,
            "medical_history": patient.medical_history,
            "last_consultation": latest_ecg.review_timestamp if latest_ecg else None,
            "total_ecg_records": total_ecgs,
            "latest_diagnosis": latest_ecg.doctor_diagnosis if latest_ecg else None
        })
    
    return result

@router.get("/ecg-records/pending", response_model=ECGListResponse)
async def get_pending_ecg_reviews(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    priority: Optional[str] = Query(None)
):
    """Get ECG records pending review"""
    
    query = db.query(ECGRecord).filter(
        ECGRecord.is_reviewed == False
    )
    
    if priority:
        query = query.filter(ECGRecord.priority_level == priority)
    
    # Prioritize urgent cases
    query = query.order_by(
        ECGRecord.priority_level == "urgent",
        ECGRecord.requires_immediate_attention,
        ECGRecord.created_at
    )
    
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
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get detailed ECG record information"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    return record

@router.put("/ecg-records/{record_id}/review")
async def review_ecg_record(
    record_id: int,
    review_data: DoctorReviewRequest,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Review and diagnose ECG record"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    if record.is_reviewed:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="ECG record already reviewed"
        )
    
    # Update record with doctor's review
    record.mark_as_reviewed(
        current_doctor.id,
        review_data.diagnosis,
        review_data.comments,
        review_data.recommendations
    )
    
    if review_data.requires_immediate_attention is not None:
        record.requires_immediate_attention = review_data.requires_immediate_attention
    
    if review_data.priority_level:
        record.priority_level = review_data.priority_level
    
    db.commit()
    db.refresh(record)
    
    return {"message": "ECG record reviewed successfully", "record": record}

@router.get("/ecg-records/reviewed", response_model=ECGListResponse)
async def get_reviewed_ecg_records(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    patient_id: Optional[int] = Query(None)
):
    """Get ECG records reviewed by the doctor"""
    
    query = db.query(ECGRecord).filter(
        ECGRecord.reviewed_by_id == current_doctor.id
    )
    
    if patient_id:
        query = query.filter(ECGRecord.patient_id == patient_id)
    
    query = query.order_by(desc(ECGRecord.review_timestamp))
    
    total = query.count()
    records = query.offset(skip).limit(limit).all()
    
    return ECGListResponse(
        records=records,
        total=total,
        page=skip // limit + 1,
        pages=(total + limit - 1) // limit,
        per_page=limit
    )

@router.post("/prescriptions", response_model=PrescriptionResponse)
async def create_prescription(
    prescription_data: PrescriptionCreate,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Create a new prescription"""
    
    # Verify patient exists
    patient = db.query(User).filter(
        User.id == prescription_data.patient_id,
        User.user_type == "patient"
    ).first()
    
    if not patient:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Patient not found"
        )
    
    # Verify ECG record if provided
    if prescription_data.ecg_record_id:
        ecg_record = db.query(ECGRecord).filter(
            ECGRecord.id == prescription_data.ecg_record_id,
            ECGRecord.patient_id == prescription_data.patient_id
        ).first()
        
        if not ecg_record:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="ECG record not found"
            )
    
    # Create prescription
    prescription_dict = prescription_data.dict()
    prescription_dict['doctor_id'] = current_doctor.id
    
    # Convert medications to proper format
    if prescription_data.medications:
        prescription_dict['medications'] = [med.dict() for med in prescription_data.medications]
    
    prescription = Prescription(**prescription_dict)
    db.add(prescription)
    db.commit()
    db.refresh(prescription)
    
    return prescription

@router.get("/prescriptions", response_model=PrescriptionListResponse)
async def get_doctor_prescriptions(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    patient_id: Optional[int] = Query(None),
    status_filter: Optional[str] = Query(None)
):
    """Get prescriptions created by the doctor"""
    
    query = db.query(Prescription).filter(
        Prescription.doctor_id == current_doctor.id
    )
    
    if patient_id:
        query = query.filter(Prescription.patient_id == patient_id)
    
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
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get prescription details"""
    
    prescription = db.query(Prescription).filter(
        Prescription.id == prescription_id,
        Prescription.doctor_id == current_doctor.id
    ).first()
    
    if not prescription:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Prescription not found"
        )
    
    return prescription

@router.put("/profile")
async def update_doctor_profile(
    profile_data: dict,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Update doctor profile information"""
    
    # Update allowed fields
    allowed_fields = [
        'full_name', 'phone', 'specialization', 'years_experience',
        'education', 'consultation_fee'
    ]
    
    for field, value in profile_data.items():
        if field in allowed_fields and value is not None:
            setattr(current_doctor, field, value)
    
    db.commit()
    db.refresh(current_doctor)
    
    return {"message": "Profile updated successfully", "doctor": current_doctor}

@router.get("/feedback", response_model=List[FeedbackResponse])
async def get_doctor_feedback(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get feedback for the doctor"""
    
    feedback = db.query(Feedback).filter(
        Feedback.reviewee_id == current_doctor.id,
        Feedback.is_approved == True
    ).order_by(desc(Feedback.created_at)).offset(skip).limit(limit).all()
    
    return feedback

@router.get("/analytics/monthly")
async def get_monthly_analytics(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Get monthly analytics for the doctor"""
    
    # Get data for the last 12 months
    end_date = datetime.utcnow()
    start_date = end_date - timedelta(days=365)
    
    # Monthly reviews
    monthly_reviews = db.query(
        func.date_trunc('month', ECGRecord.review_timestamp).label('month'),
        func.count(ECGRecord.id).label('count')
    ).filter(
        ECGRecord.reviewed_by_id == current_doctor.id,
        ECGRecord.review_timestamp >= start_date
    ).group_by('month').order_by('month').all()
    
    # Monthly prescriptions
    monthly_prescriptions = db.query(
        func.date_trunc('month', Prescription.created_at).label('month'),
        func.count(Prescription.id).label('count')
    ).filter(
        Prescription.doctor_id == current_doctor.id,
        Prescription.created_at >= start_date
    ).group_by('month').order_by('month').all()
    
    return {
        "monthly_reviews": [{"month": str(r.month), "count": r.count} for r in monthly_reviews],
        "monthly_prescriptions": [{"month": str(p.month), "count": p.count} for p in monthly_prescriptions]
    }

@router.post("/complaints")
async def submit_doctor_complaint(
    complaint_data: dict,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Submit a complaint from doctor about services or technical issues"""
    from app.models.complaint import Complaint
    
    # Create complaint
    complaint_dict = {
        'complainant_id': current_doctor.id,
        'subject': complaint_data.get('subject'),
        'description': complaint_data.get('description'),
        'category': complaint_data.get('category', 'technical'),
        'priority': complaint_data.get('priority', 'normal'),
        'contact_email': complaint_data.get('contact_email'),
        'contact_phone': complaint_data.get('contact_phone')
    }
    
    complaint = Complaint(**complaint_dict)
    db.add(complaint)
    db.commit()
    db.refresh(complaint)
    
    return {
        "id": complaint.id,
        "subject": complaint.subject,
        "category": complaint.category,
        "status": complaint.status,
        "created_at": complaint.created_at,
        "message": "Complaint submitted successfully"
    }

@router.get("/complaints")
async def get_doctor_complaints(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get doctor's submitted complaints"""
    from app.models.complaint import Complaint
    
    complaints = db.query(Complaint).filter(
        Complaint.complainant_id == current_doctor.id
    ).order_by(desc(Complaint.created_at)).offset(skip).limit(limit).all()
    
    total = db.query(Complaint).filter(
        Complaint.complainant_id == current_doctor.id
    ).count()
    
    return {
        "complaints": [
            {
                "id": c.id,
                "subject": c.subject,
                "description": c.description,
                "category": c.category,
                "priority": c.priority,
                "status": c.status,
                "admin_response": c.admin_response,
                "created_at": c.created_at,
                "resolution_timestamp": c.resolution_timestamp
            } for c in complaints
        ],
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }

@router.post("/feedback/submit")
async def submit_doctor_feedback(
    feedback_data: dict,
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db)
):
    """Submit feedback/rating from doctor about the app or services"""
    
    # Create feedback
    feedback_dict = {
        'reviewer_id': current_doctor.id,
        'feedback_type': feedback_data.get('feedback_type', 'app'),
        'rating': feedback_data.get('rating'),
        'title': feedback_data.get('title'),
        'review_text': feedback_data.get('review_text'),
        'service_category': feedback_data.get('service_category'),
        'is_anonymous': feedback_data.get('is_anonymous', False)
    }
    
    feedback = Feedback(**feedback_dict)
    db.add(feedback)
    db.commit()
    db.refresh(feedback)
    
    return {
        "id": feedback.id,
        "rating": feedback.rating,
        "feedback_type": feedback.feedback_type,
        "created_at": feedback.created_at,
        "message": "Feedback submitted successfully"
    }

@router.get("/feedback/submitted")
async def get_doctor_submitted_feedback(
    current_doctor: User = Depends(get_current_doctor_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100)
):
    """Get doctor's submitted feedback"""
    
    feedback = db.query(Feedback).filter(
        Feedback.reviewer_id == current_doctor.id
    ).order_by(desc(Feedback.created_at)).offset(skip).limit(limit).all()
    
    total = db.query(Feedback).filter(
        Feedback.reviewer_id == current_doctor.id
    ).count()
    
    return {
        "feedback": [
            {
                "id": f.id,
                "rating": f.rating,
                "title": f.title,
                "review_text": f.review_text,
                "feedback_type": f.feedback_type,
                "service_category": f.service_category,
                "is_approved": f.is_approved,
                "created_at": f.created_at
            } for f in feedback
        ],
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }
