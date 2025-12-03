"""
ECG analysis routes for handling ECG uploads, analysis, and reports
"""
from fastapi import APIRouter, Depends, HTTPException, status, File, UploadFile, Query
from sqlalchemy.orm import Session
from sqlalchemy import desc, func
from typing import List, Optional
import os
import shutil
from datetime import datetime

from app.core.database import get_db
from app.core.deps import get_current_user, get_current_patient_user
from app.core.config import settings
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.schemas.ecg_record import (
    ECGRecordResponse, ECGAnalysisResult, 
    ECGListResponse, ECGStatsResponse, ECGReportRequest
)
from app.services.ecg_service import ECGService
from app.services.ml_service import MLService
from app.services.pdf_service import PDFService
from app.services.ecg_validator import get_ecg_validator
from app.core.logging_utils import with_timing
import logging
logger = logging.getLogger("app")

router = APIRouter()


@router.get("/model-status")
async def model_status():
    """Return ECG model status"""
    service = MLService()
    try:
        if service._predictor is not None:
            return {
                "status": "loaded",
                "model": "ResNet18_ECG",
                "classes": service.class_names,
                "device": str(service._predictor.device)
            }
        else:
            return {
                "status": "not_loaded",
                "error": "ECG predictor not available"
            }
    except Exception as e:
        return {
            "status": "error",
            "error": str(e)
        }

@router.post("/upload", response_model=ECGRecordResponse)
async def upload_ecg(
    file: UploadFile = File(...),
    symptoms: Optional[str] = None,
    patient_notes: Optional[str] = None,
    priority_level: str = "normal",
    current_user: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Upload ECG file for analysis"""
    
    # Validate file type
    allowed_extensions = ['.jpg', '.jpeg', '.png', '.pdf']
    file_extension = os.path.splitext(file.filename)[1].lower()
    if file_extension not in allowed_extensions:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid file type. Only JPG, PNG, and PDF files are allowed"
        )
    
    # Validate file size
    file_size = 0
    content = await file.read()
    file_size = len(content)
    
    if file_size > settings.MAX_FILE_SIZE:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"File size exceeds maximum limit of {settings.MAX_FILE_SIZE / (1024*1024):.1f}MB"
        )
    
    # Validate that the image is actually an ECG (not a random image like football, etc.)
    if file_extension in ['.jpg', '.jpeg', '.png']:  # Only validate image files, skip PDF
        try:
            validator = get_ecg_validator()
            validation_result = validator.validate_image(content)
            
            if not validation_result['is_valid']:
                logger.warning(f"ECG validation failed for file {file.filename}: {validation_result['reason']}")
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=validation_result['reason']
                )
            
            logger.info(f"ECG validation passed with confidence {validation_result['confidence']:.2f}")
            
        except HTTPException:
            raise  # Re-raise HTTP exceptions
        except Exception as e:
            logger.error(f"Error during ECG validation: {str(e)}", exc_info=True)
            # Don't block upload if validation fails due to technical error
            logger.warning("Proceeding with upload despite validation error")
    
    # Reset file pointer
    await file.seek(0)
    
    # Create upload directory
    os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
    
    # Generate unique filename
    timestamp = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
    filename = f"ecg_{current_user.id}_{timestamp}_{file.filename}"
    file_path = os.path.join(settings.UPLOAD_DIR, filename)
    
    # Save file
    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to save file: {str(e)}"
        )
    
    # Create ECG record
    ecg_record = ECGRecord(
        patient_id=current_user.id,
        original_filename=file.filename,
        file_path=file_path,
        file_size=file_size,
        symptoms=symptoms,
        patient_notes=patient_notes,
        priority_level=priority_level
    )
    
    db.add(ecg_record)
    db.commit()
    db.refresh(ecg_record)
    
    return ecg_record

@router.post("/analyze/{record_id}", response_model=ECGAnalysisResult)
async def analyze_ecg(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Analyze ECG using ML model"""
    
    # Get ECG record
    ecg_record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not ecg_record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and ecg_record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    # Initialize services
    ml_service = MLService()
    
    try:
        # Prepare data for ML service - pass file_path directly
        processed_data = {
            'file_path': ecg_record.file_path
        }
        
        # Run ML analysis
        start_time = datetime.utcnow()
        analysis_result = await ml_service.analyze_ecg(processed_data)
        processing_time = (datetime.utcnow() - start_time).total_seconds()
        
        # Update ECG record with results
        ecg_record.ai_prediction = analysis_result['prediction']
        ecg_record.confidence_score = analysis_result['confidence']
        ecg_record.analysis_details = analysis_result['details']
        ecg_record.processing_time = processing_time
        
        # Set priority based on analysis
        severity = analysis_result.get('severity', 'unknown')
        requires_attention = analysis_result.get('requires_immediate_attention', False)
        
        if requires_attention or severity == 'critical':
            ecg_record.requires_immediate_attention = True
            ecg_record.priority_level = "urgent"
        elif severity == 'severe':
            ecg_record.priority_level = "high"
        elif severity == 'moderate':
            ecg_record.priority_level = "normal"
        
        db.commit()
        db.refresh(ecg_record)
        
        return ECGAnalysisResult(
            prediction=analysis_result['prediction'],
            confidence=analysis_result['confidence'],
            details=analysis_result['details'],
            processing_time=processing_time,
            recommendations=analysis_result.get('recommendations', [])
        )
        
    except Exception as e:
        logger.error(f"Analysis failed for record {record_id}: {str(e)}", exc_info=True)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Analysis failed: {str(e)}"
        )


@router.get("/records", response_model=ECGListResponse)
async def get_ecg_records(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    status_filter: Optional[str] = Query(None),
    patient_id: Optional[int] = Query(None)
):
    """Get ECG records based on user type and filters"""
    
    query = db.query(ECGRecord)
    
    # Apply role-based filtering
    if current_user.user_type == "patient":
        query = query.filter(ECGRecord.patient_id == current_user.id)
    elif current_user.user_type == "doctor":
        if patient_id:
            query = query.filter(ECGRecord.patient_id == patient_id)
        # Doctors can see all records for review
    # Admins can see all records
    
    # Apply status filter
    if status_filter:
        if status_filter == "reviewed":
            query = query.filter(ECGRecord.is_reviewed == True)
        elif status_filter == "pending":
            query = query.filter(ECGRecord.is_reviewed == False)
        elif status_filter == "urgent":
            query = query.filter(ECGRecord.priority_level == "urgent")
    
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

@router.get("/records/{record_id}", response_model=ECGRecordResponse)
async def get_ecg_record(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get specific ECG record details"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    return record

@router.get("/records/{record_id}/download")
async def download_ecg_file(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Download original ECG file"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    if not os.path.exists(record.file_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="File not found"
        )
    
    from fastapi.responses import FileResponse
    return FileResponse(
        record.file_path,
        filename=record.original_filename,
        media_type='application/octet-stream'
    )

@router.post("/records/{record_id}/generate-report")
async def generate_ecg_report(
    record_id: int,
    report_request: ECGReportRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Generate comprehensive ECG report"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    try:
        pdf_service = PDFService()
        report_path = await pdf_service.generate_ecg_report(
            record, 
            report_request.dict()
        )
        
        # Update record with report path
        record.report_path = report_path
        record.report_status = "final"
        db.commit()
        
        return {
            "message": "Report generated successfully",
            "report_path": report_path,
            "download_url": f"/api/ecg/reports/{record_id}/download"
        }
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Report generation failed: {str(e)}"
        )

@router.get("/reports/{record_id}/download")
async def download_ecg_report(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Download generated ECG report"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    if not record.report_path or not os.path.exists(record.report_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found"
        )
    
    from fastapi.responses import FileResponse
    filename = f"ECG_Report_{record.id}_{record.patient.full_name.replace(' ', '_')}.pdf"
    return FileResponse(
        record.report_path,
        filename=filename,
        media_type='application/pdf'
    )

@router.get("/stats", response_model=ECGStatsResponse)
async def get_ecg_stats(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get ECG analysis statistics"""
    
    query = db.query(ECGRecord)
    
    # Apply role-based filtering
    if current_user.user_type == "patient":
        query = query.filter(ECGRecord.patient_id == current_user.id)
    elif current_user.user_type == "doctor":
        query = query.filter(ECGRecord.reviewed_by_id == current_user.id)
    
    total_records = query.count()
    pending_review = query.filter(ECGRecord.is_reviewed == False).count()
    reviewed_records = query.filter(ECGRecord.is_reviewed == True).count()
    abnormal_findings = query.filter(
        ECGRecord.ai_prediction.ilike('%abnormal%')
    ).count()
    urgent_cases = query.filter(ECGRecord.priority_level == "urgent").count()
    
    # Calculate average processing time
    avg_processing_time = db.query(func.avg(ECGRecord.processing_time)).filter(
        ECGRecord.processing_time.isnot(None)
    ).scalar() or 0.0
    
    return ECGStatsResponse(
        total_records=total_records,
        pending_review=pending_review,
        reviewed_records=reviewed_records,
        abnormal_findings=abnormal_findings,
        urgent_cases=urgent_cases,
        average_processing_time=round(avg_processing_time, 2)
    )

@router.delete("/records/{record_id}")
async def delete_ecg_record(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete ECG record (patient or admin only)"""
    
    record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    elif current_user.user_type == "doctor":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Doctors cannot delete ECG records"
        )
    
    # Delete associated files
    try:
        if os.path.exists(record.file_path):
            os.remove(record.file_path)
        if record.report_path and os.path.exists(record.report_path):
            os.remove(record.report_path)
    except Exception as e:
        # Log error but don't fail the deletion
        pass
    
    # Delete record
    db.delete(record)
    db.commit()
    
    return {"message": "ECG record deleted successfully"}

@router.post("/records/{record_id}/generate-report")
async def generate_ecg_report(
    record_id: int,
    report_options: dict = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Generate PDF report for ECG record"""
    from app.services.pdf_service import PDFService
    
    # Get ECG record
    ecg_record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not ecg_record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and ecg_record.patient_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Access denied"
        )
    
    # Initialize PDF service
    pdf_service = PDFService()
    
    try:
        # Default options
        options = {
            'include_ai_analysis': True,
            'include_doctor_review': True,
            'include_recommendations': True,
            'format': 'pdf',
            'enhanced': False
        }
        
        # Override with provided options
        if report_options:
            options.update(report_options)
        
        # Generate report
        report_path = await pdf_service.generate_ecg_report(ecg_record, options)
        
        # Update ECG record with report path
        ecg_record.report_path = report_path
        ecg_record.report_status = "completed"
        db.commit()
        
        return {
            "message": "Report generated successfully",
            "report_id": ecg_record.id,
            "report_path": report_path,
            "download_url": f"/api/ecg/reports/{record_id}/download"
        }
        
    except Exception as e:
        logger.error(f"Error generating report for record {record_id}: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to generate report: {str(e)}"
        )

@router.get("/reports/{record_id}/download")
async def download_ecg_report(
    record_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Download ECG report PDF"""
    from fastapi.responses import FileResponse
    
    # Get ECG record
    ecg_record = db.query(ECGRecord).filter(ECGRecord.id == record_id).first()
    if not ecg_record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="ECG record not found"
        )
    
    # Check permissions
    if current_user.user_type == "patient" and ecg_record.patient_id != current_user.id:
        if current_user.user_type == "doctor" and ecg_record.reviewed_by_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Access denied"
            )
    
    # Check if report exists
    if not ecg_record.report_path or not os.path.exists(ecg_record.report_path):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found. Please generate the report first."
        )
    
    # Return file
    filename = os.path.basename(ecg_record.report_path)
    return FileResponse(
        path=ecg_record.report_path,
        filename=filename,
        media_type='application/pdf'
    )
