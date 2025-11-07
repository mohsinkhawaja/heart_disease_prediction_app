from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Any
from app.core.database import get_db
from app.core.security import get_current_user, get_current_admin
from app.models.user import User
from app.models.complaint import Complaint
from app.schemas.complaint import ComplaintCreate, ComplaintResponse, ComplaintUpdateRequest

router = APIRouter()

@router.post("/complaints", response_model=ComplaintResponse)
async def create_complaint(
    complaint_in: ComplaintCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Create a new complaint
    """
    # Check if complained about user exists
    complained_about = db.query(User).filter(User.id == complaint_in.complained_about_id).first()
    if not complained_about:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    db_complaint = Complaint(
        **complaint_in.dict(),
        complainant_id=current_user.id,
        status="pending"
    )
    db.add(db_complaint)
    db.commit()
    db.refresh(db_complaint)
    return db_complaint

@router.get("/complaints", response_model=List[ComplaintResponse])
async def get_complaints(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Get list of complaints
    """
    # Admins can see all complaints
    if current_user.is_admin:
        return db.query(Complaint).offset(skip).limit(limit).all()
    
    # Others can only see their own complaints
    return db.query(Complaint).filter(
        Complaint.complainant_id == current_user.id
    ).offset(skip).limit(limit).all()

@router.put("/complaints/{complaint_id}", response_model=ComplaintResponse)
async def update_complaint_status(
    complaint_id: int,
    complaint_update: ComplaintUpdateRequest,
    db: Session = Depends(get_db),
    current_admin: User = Depends(get_current_admin)
) -> Any:
    """
    Update complaint status (admin only)
    """
    complaint = db.query(Complaint).filter(Complaint.id == complaint_id).first()
    if not complaint:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Complaint not found"
        )
    
    for field, value in complaint_update.dict(exclude_unset=True).items():
        setattr(complaint, field, value)
    
    db.commit()
    db.refresh(complaint)
    return complaint
