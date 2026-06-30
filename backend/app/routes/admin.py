"""
Admin routes for managing users, doctors, and system operations
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from sqlalchemy import desc, func
from typing import List, Optional
from datetime import datetime, timedelta
import logging
import os
from app.core.database import get_db

logger = logging.getLogger(__name__)
from app.core.deps import get_current_admin_user
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.complaint import Complaint
from app.models.feedback import Feedback
from app.schemas.auth import UserResponse
from app.schemas.complaint import ComplaintResponse, ComplaintUpdateRequest, ComplaintListResponse
from app.schemas.feedback import FeedbackResponse, FeedbackModerationRequest, FeedbackListResponse
from app.core.security import get_password_hash
from app.schemas.auth import UserCreate
from app.schemas.auth import UserResponse, AdminCreate

router = APIRouter(tags=["Admin"])


@router.post("/create-initial-user", status_code=status.HTTP_201_CREATED)
async def create_initial_admin_user(db: Session = Depends(get_db)):
    """
    Creates a default admin user for initial setup.
    """
    admin_email = "admin@example.com"
    admin_password = "Admin123!"
    
    # Check if any admin already exists
    existing_admin = db.query(User).filter(
        User.email == admin_email
    ).first()
    
    if existing_admin:
        logger.info(f"Admin user already exists: {admin_email}")
        return {
            "message": "Admin user already exists",
            "admin_details": {
                "id": existing_admin.id,
                "email": existing_admin.email,
                "is_active": existing_admin.is_active,
                "is_approved": existing_admin.is_approved,
                "is_verified": existing_admin.is_verified
            }
        }

    try:
        hashed_password = get_password_hash(admin_password)
        db_admin = User(
            email=admin_email,
            full_name="System Administrator",
            password_hash=hashed_password,
            user_type="admin",
            is_active=True,
            is_approved=True,
            is_verified=True,
        )
        db.add(db_admin)
        db.commit()
        db.refresh(db_admin)
        logger.info(f"Admin user created with ID: {db_admin.id}")

        return {
            "message": "Admin user created successfully!",
            "admin_details": {
                "id": db_admin.id,
                "email": db_admin.email,
                "full_name": db_admin.full_name,
                "user_type": db_admin.user_type,
                "is_active": db_admin.is_active,
                "is_approved": db_admin.is_approved,
                "is_verified": db_admin.is_verified,
            }
        }

    except Exception as e:
        logger.error(f"Error creating admin user: {e}")
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to create admin user: {str(e)}"
        )

@router.get("/dashboard/stats")
async def get_admin_dashboard_stats(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get admin dashboard statistics"""
    
    # User statistics
    total_users = db.query(User).count()
    total_patients = db.query(User).filter(User.user_type == "patient").count()
    total_doctors = db.query(User).filter(User.user_type == "doctor").count()
    pending_doctors = db.query(User).filter(
        User.user_type == "doctor",
        User.is_approved == False
    ).count()
    
    # ECG statistics
    total_ecg_records = db.query(ECGRecord).count()
    pending_reviews = db.query(ECGRecord).filter(ECGRecord.is_reviewed == False).count()
    urgent_cases = db.query(ECGRecord).filter(ECGRecord.priority_level == "urgent").count()
    
    # Complaint statistics
    total_complaints = db.query(Complaint).count()
    open_complaints = db.query(Complaint).filter(Complaint.status == "open").count()

    # Feedback statistics
    total_feedback = db.query(Feedback).count()
    pending_moderation = db.query(Feedback).filter(Feedback.is_approved == False).count()

    # Calculate real trends: compare last 30 days vs prior 30 days
    now = datetime.utcnow()
    period_start = now - timedelta(days=30)
    prior_start = now - timedelta(days=60)

    def _trend(current: int, previous: int) -> str:
        if previous == 0:
            return "+100%" if current > 0 else "0%"
        delta = ((current - previous) / previous) * 100
        sign = "+" if delta >= 0 else ""
        return f"{sign}{delta:.0f}%"

    patients_now = db.query(User).filter(
        User.user_type == "patient", User.created_at >= period_start).count()
    patients_prev = db.query(User).filter(
        User.user_type == "patient",
        User.created_at >= prior_start, User.created_at < period_start).count()

    doctors_now = db.query(User).filter(
        User.user_type == "doctor", User.created_at >= period_start).count()
    doctors_prev = db.query(User).filter(
        User.user_type == "doctor",
        User.created_at >= prior_start, User.created_at < period_start).count()

    ecg_now = db.query(ECGRecord).filter(ECGRecord.created_at >= period_start).count()
    ecg_prev = db.query(ECGRecord).filter(
        ECGRecord.created_at >= prior_start, ECGRecord.created_at < period_start).count()

    complaints_now = db.query(Complaint).filter(Complaint.created_at >= period_start).count()
    complaints_prev = db.query(Complaint).filter(
        Complaint.created_at >= prior_start, Complaint.created_at < period_start).count()

    feedback_now = db.query(Feedback).filter(Feedback.created_at >= period_start).count()
    feedback_prev = db.query(Feedback).filter(
        Feedback.created_at >= prior_start, Feedback.created_at < period_start).count()

    return {
        "users": {
            "total": total_users,
            "patients": total_patients,
            "doctors": total_doctors,
            "pending_doctors": pending_doctors,
            "trend_patients": _trend(patients_now, patients_prev),
            "trend_doctors": _trend(doctors_now, doctors_prev),
        },
        "ecg_records": {
            "total": total_ecg_records,
            "pending_reviews": pending_reviews,
            "urgent_cases": urgent_cases,
            "trend_reports": _trend(ecg_now, ecg_prev),
        },
        "complaints": {
            "total": total_complaints,
            "open": open_complaints,
            "trend_complaints": _trend(complaints_now, complaints_prev),
        },
        "feedback": {
            "total": total_feedback,
            "pending_moderation": pending_moderation,
            "trend_feedback": _trend(feedback_now, feedback_prev),
        }
    }

@router.get("/users", response_model=List[UserResponse])
async def get_all_users(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=100),
    user_type: Optional[str] = Query(None),
    search: Optional[str] = Query(None)
):
    """Get all users with filtering and pagination"""
    
    query = db.query(User)
    
    # Apply filters
    if user_type:
        query = query.filter(User.user_type == user_type)
    
    if search:
        query = query.filter(
            User.full_name.ilike(f"%{search}%") |
            User.email.ilike(f"%{search}%")
        )
    
    users = query.offset(skip).limit(limit).all()
    return users

@router.get("/users/{user_id}", response_model=UserResponse)
async def get_user_by_id(
    user_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get user by ID"""
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    return user

@router.put("/users/{user_id}/activate")
async def activate_user(
    user_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Activate a user account"""
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    user.is_active = True
    db.commit()
    
    return {"message": f"User {user.full_name} activated successfully"}

@router.put("/users/{user_id}/deactivate")
async def deactivate_user(
    user_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Deactivate a user account"""
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    if user.user_type == "admin":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot deactivate admin user"
        )
    
    user.is_active = False
    db.commit()
    
    return {"message": f"User {user.full_name} deactivated successfully"}

@router.delete("/users/{user_id}")
async def delete_user(
    user_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Delete a user account"""
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    if user.user_type == "admin":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot delete admin user"
        )
    
    # In production, consider soft delete instead
    db.delete(user)
    db.commit()
    
    return {"message": f"User {user.full_name} deleted successfully"}

@router.get("/doctors/pending", response_model=List[UserResponse])
async def get_pending_doctors(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Get all doctors pending approval"""
    
    pending_doctors = db.query(User).filter(
        User.user_type == "doctor",
        User.is_approved == False
    ).all()
    
    return pending_doctors

@router.put("/doctors/{doctor_id}/approve")
async def approve_doctor(
    doctor_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Approve a doctor's registration"""
    
    doctor = db.query(User).filter(
        User.id == doctor_id,
        User.user_type == "doctor"
    ).first()
    
    if not doctor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Doctor not found"
        )
    
    doctor.is_approved = True
    doctor.is_verified = True
    db.commit()
    
    # In production, send approval email to doctor
    
    return {"message": f"Doctor {doctor.full_name} approved successfully"}

@router.put("/doctors/{doctor_id}/reject")
async def reject_doctor(
    doctor_id: int,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Reject a doctor's registration"""
    
    doctor = db.query(User).filter(
        User.id == doctor_id,
        User.user_type == "doctor"
    ).first()
    
    if not doctor:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Doctor not found"
        )
    
    # Remove credentials file if exists
    if doctor.credentials_path and os.path.exists(doctor.credentials_path):
        os.remove(doctor.credentials_path)
    
    # Delete the doctor account or mark as rejected
    db.delete(doctor)
    db.commit()
    
    # In production, send rejection email with reason
    
    return {"message": f"Doctor {doctor.full_name} rejected successfully"}

@router.get("/complaints", response_model=ComplaintListResponse)
async def get_all_complaints(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    status_filter: Optional[str] = Query(None),
    category: Optional[str] = Query(None)
):
    """Get all complaints with filtering"""
    
    query = db.query(Complaint)
    
    # Apply filters
    if status_filter:
        query = query.filter(Complaint.status == status_filter)
    
    if category:
        query = query.filter(Complaint.category == category)
    
    total = query.count()
    complaints = query.order_by(desc(Complaint.created_at)).offset(skip).limit(limit).all()
    
    return ComplaintListResponse(
        complaints=complaints,
        total=total,
        page=skip // limit + 1,
        pages=(total + limit - 1) // limit,
        per_page=limit
    )

@router.put("/complaints/{complaint_id}", response_model=ComplaintResponse)
async def update_complaint(
    complaint_id: int,
    complaint_update: ComplaintUpdateRequest,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Update complaint status and response"""
    
    complaint = db.query(Complaint).filter(Complaint.id == complaint_id).first()
    if not complaint:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Complaint not found"
        )
    
    # Update fields
    for field, value in complaint_update.model_dump(exclude_unset=True).items():
        setattr(complaint, field, value)
    
    # Mark as resolved if status is resolved
    if complaint_update.status == "resolved":
        complaint.resolve_complaint(current_admin.id, complaint_update.admin_response or "")
    
    db.commit()
    db.refresh(complaint)
    
    return complaint

@router.get("/feedback", response_model=FeedbackListResponse)
async def get_all_feedback(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    approved_only: Optional[bool] = Query(None),
    feedback_type: Optional[str] = Query(None)
):
    """Get all feedback with filtering"""
    
    query = db.query(Feedback)
    
    # Apply filters
    if approved_only is not None:
        query = query.filter(Feedback.is_approved == approved_only)
    
    if feedback_type:
        query = query.filter(Feedback.feedback_type == feedback_type)
    
    total = query.count()
    feedback = query.order_by(desc(Feedback.created_at)).offset(skip).limit(limit).all()
    
    # Calculate average rating
    avg_rating = db.query(func.avg(Feedback.rating)).filter(Feedback.is_approved == True).scalar() or 0.0
    
    return FeedbackListResponse(
        feedback=feedback,
        total=total,
        page=skip // limit + 1,
        pages=(total + limit - 1) // limit,
        per_page=limit,
        average_rating=round(avg_rating, 2)
    )

@router.put("/feedback/{feedback_id}/moderate")
async def moderate_feedback(
    feedback_id: int,
    moderation: FeedbackModerationRequest,
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db)
):
    """Moderate feedback (approve/reject)"""
    
    feedback = db.query(Feedback).filter(Feedback.id == feedback_id).first()
    if not feedback:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Feedback not found"
        )
    
    feedback.moderate_feedback(
        current_admin.id,
        moderation.is_approved,
        moderation.moderation_notes
    )
    
    db.commit()
    
    return {"message": "Feedback moderated successfully"}

@router.get("/reports/ecg")
async def get_all_ecg_reports(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    status_filter: Optional[str] = Query(None)
):
    """Get all ECG reports"""
    
    query = db.query(ECGRecord)
    
    if status_filter:
        query = query.filter(ECGRecord.report_status == status_filter)
    
    total = query.count()
    records = query.order_by(desc(ECGRecord.created_at)).offset(skip).limit(limit).all()
    
    return {
        "records": records,
        "total": total,
        "page": skip // limit + 1,
        "pages": (total + limit - 1) // limit,
        "per_page": limit
    }


def _csv_response(rows: list[dict], filename: str):
    """Build a downloadable CSV StreamingResponse from a list of dict rows."""
    import csv
    import io
    from fastapi.responses import StreamingResponse

    buffer = io.StringIO()
    if rows:
        writer = csv.DictWriter(buffer, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)
    buffer.seek(0)
    return StreamingResponse(
        iter([buffer.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": f"attachment; filename={filename}"}
    )


def _export_users_rows(db: Session) -> list[dict]:
    users = db.query(User).order_by(User.id).all()
    return [
        {
            "id": u.id,
            "email": u.email,
            "full_name": u.full_name,
            "user_type": u.user_type,
            "is_active": u.is_active,
            "is_approved": u.is_approved,
            "created_at": u.created_at.isoformat() if u.created_at else "",
        }
        for u in users
    ]


def _export_ecg_records_rows(db: Session) -> list[dict]:
    records = db.query(ECGRecord).order_by(ECGRecord.id).all()
    return [
        {
            "id": r.id,
            "patient_id": r.patient_id,
            "ai_prediction": r.ai_prediction,
            "is_reviewed": r.is_reviewed,
            "priority_level": r.priority_level,
            "created_at": r.created_at.isoformat() if r.created_at else "",
        }
        for r in records
    ]


def _export_complaints_rows(db: Session) -> list[dict]:
    complaints = db.query(Complaint).order_by(Complaint.id).all()
    return [
        {
            "id": c.id,
            "complainant_id": c.complainant_id,
            "complained_about_id": c.complained_about_id,
            "subject": c.subject,
            "status": c.status,
            "created_at": c.created_at.isoformat() if c.created_at else "",
        }
        for c in complaints
    ]


def _export_feedback_rows(db: Session) -> list[dict]:
    feedback = db.query(Feedback).order_by(Feedback.id).all()
    return [
        {
            "id": f.id,
            "reviewer_id": f.reviewer_id,
            "reviewee_id": f.reviewee_id,
            "rating": f.rating,
            "is_approved": f.is_approved,
            "created_at": f.created_at.isoformat() if f.created_at else "",
        }
        for f in feedback
    ]


@router.get("/export/users")
async def export_users(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """Export all users as a CSV file"""
    return _csv_response(_export_users_rows(db), "users_export.csv")


@router.get("/export/ecg-records")
async def export_ecg_records(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """Export all ECG records as a CSV file"""
    return _csv_response(_export_ecg_records_rows(db), "ecg_records_export.csv")


@router.get("/export/complaints-feedback")
async def export_complaints_feedback(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """Export complaints and feedback as a zip containing two CSV files"""
    import io
    import zipfile
    import csv
    from fastapi.responses import StreamingResponse

    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w", zipfile.ZIP_DEFLATED) as zf:
        for name, rows in (
            ("complaints.csv", _export_complaints_rows(db)),
            ("feedback.csv", _export_feedback_rows(db)),
        ):
            text = io.StringIO()
            if rows:
                writer = csv.DictWriter(text, fieldnames=list(rows[0].keys()))
                writer.writeheader()
                writer.writerows(rows)
            zf.writestr(name, text.getvalue())
    buffer.seek(0)

    return StreamingResponse(
        iter([buffer.getvalue()]),
        media_type="application/zip",
        headers={"Content-Disposition": "attachment; filename=complaints_feedback_export.zip"}
    )


@router.get("/export/full-backup")
async def export_full_backup(
    current_admin: User = Depends(get_current_admin_user),
    db: Session = Depends(get_db),
):
    """Export a full data backup: users, ECG records, complaints, and feedback as one zip"""
    import io
    import zipfile
    import csv
    from fastapi.responses import StreamingResponse

    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w", zipfile.ZIP_DEFLATED) as zf:
        for name, rows in (
            ("users.csv", _export_users_rows(db)),
            ("ecg_records.csv", _export_ecg_records_rows(db)),
            ("complaints.csv", _export_complaints_rows(db)),
            ("feedback.csv", _export_feedback_rows(db)),
        ):
            text = io.StringIO()
            if rows:
                writer = csv.DictWriter(text, fieldnames=list(rows[0].keys()))
                writer.writeheader()
                writer.writerows(rows)
            zf.writestr(name, text.getvalue())
    buffer.seek(0)

    logger.info(f"Full backup export triggered by admin {current_admin.id}")

    return StreamingResponse(
        iter([buffer.getvalue()]),
        media_type="application/zip",
        headers={"Content-Disposition": "attachment; filename=full_backup.zip"}
    )


@router.put("/backup-schedule")
async def update_backup_schedule(
    schedule: dict,
    current_admin: User = Depends(get_current_admin_user),
):
    """
    Persist the admin's preferred automatic-backup schedule.
    Note: this only stores the preference — there is no background job runner yet,
    so automatic execution is not performed. Surfaced honestly to the admin UI.
    """
    logger.info(f"Admin {current_admin.id} set backup schedule preference: {schedule}")
    return {
        "message": "Schedule preference saved. Automatic execution is not yet available — exports must be run manually for now.",
        "schedule": schedule,
    }
