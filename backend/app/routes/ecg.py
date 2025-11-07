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
import numpy as np
import cv2
from ai_models.inference.multi_model_inference import get_inference
from app.schemas.predict import PredictRequest, PredictResponse, PredictionResult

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
from app.core.logging_utils import with_timing
import logging
logger = logging.getLogger("app")

router = APIRouter()


@router.get("/model-status")
async def model_status():
    """Return load / metadata status for all deployed medical AI models."""
    service = MLService()
    return {"models": service.system_status()}


@router.post("/predict", response_model=PredictResponse)
@with_timing("unified_predict")
async def unified_predict(
    payload: PredictRequest,
    current_user: User = Depends(get_current_user)
):
    """Unified prediction endpoint for all deployed medical AI models.

    Image model accepts 2D/3D arrays (auto-resize to 224x224). Signal models accept 1D numeric arrays.
    """
    warnings = []
    model_name = payload.model
    raw_data = payload.data
    np_data = np.array(raw_data, dtype=np.float32)

    if payload.reshape:
        try:
            np_data = np_data.reshape(tuple(payload.reshape))
        except Exception:
            raise HTTPException(status_code=400, detail="Invalid reshape for provided data length")

    expected_shapes = {"ecg_image": (224, 224), "arrhythmia": (187,), "heart_sound": (3000,)}

    if model_name == "ecg_image":
        if np_data.ndim == 1:
            side = int(np.sqrt(np_data.size))
            if side * side != np_data.size:
                raise HTTPException(status_code=400, detail="Cannot infer square image from flat array")
            np_data = np_data.reshape(side, side)
        if np_data.ndim == 2:
            np_data = cv2.resize(np_data, expected_shapes[model_name])
            np_data = np_data[:, :, None]
        elif np_data.ndim == 3 and np_data.shape[:2] != expected_shapes[model_name]:
            np_data = cv2.resize(np_data, expected_shapes[model_name])
        if np_data.shape[-1] == 1:
            np_data = np.repeat(np_data, 3, axis=-1)
        if np_data.max() > 1.0:
            np_data = np_data / 255.0
        model_input = np_data.reshape(1, 224, 224, 3)
    else:
        target_len = expected_shapes[model_name][0]
        if np_data.ndim > 1:
            np_data = np_data.flatten()
        if np_data.size > target_len:
            warnings.append("Input truncated to expected length")
            np_data = np_data[:target_len]
        elif np_data.size < target_len:
            pad = target_len - np_data.size
            warnings.append("Input zero-padded to expected length")
            np_data = np.pad(np_data, (0, pad))
        std = float(np.std(np_data))
        if std > 0:
            np_data = (np_data - float(np.mean(np_data))) / (std + 1e-8)
        model_input = np_data.reshape(1, target_len, 1)

    inference = get_inference()
    start = datetime.utcnow()
    pred = inference.predict("ecg_image" if model_name == "ecg_image" else model_name, model_input)
    elapsed_ms = (datetime.utcnow() - start).total_seconds() * 1000.0
    if "error" in pred:
        raise HTTPException(status_code=500, detail=pred["error"])

    raw_output = pred["result"].get("raw_output", [])
    top_index = pred["result"].get("top_index")
    top_probability = None
    if top_index is not None and 0 <= top_index < len(raw_output):
        top_probability = float(raw_output[top_index])

    labels = None
    if model_name == "ecg_image":
        labels = MLService().class_names
    elif raw_output:
        labels = [f"Class_{i}" for i in range(len(raw_output))]

    response = PredictResponse(
        model=model_name,
        input_shape=list(np.array(payload.data).shape),
        processed_shape=list(model_input.shape),
        result=PredictionResult(
            top_index=top_index,
            top_probability=top_probability,
            raw_output=[float(x) for x in raw_output],
            labels=labels,
        ),
        metadata=pred.get("metadata", {}),
        processing_ms=round(elapsed_ms, 2),
        warnings=warnings,
        timestamp=datetime.utcnow().isoformat(),
    )
    return response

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

@router.post("/upload-signal")
async def upload_arrhythmia_signal(
    data: List[float],
    current_user: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Upload raw 1D ECG beat sequence (length ~187) for arrhythmia model analysis.
    Stores a minimal ECGRecord with AI analysis (no file)."""
    if not data or len(data) < 50:
        raise HTTPException(status_code=400, detail="Insufficient signal length")
    np_data = np.array(data, dtype=np.float32)
    inference = get_inference()
    target_len = 187
    if np_data.size > target_len:
        np_data = np_data[:target_len]
    elif np_data.size < target_len:
        np_data = np.pad(np_data, (0, target_len - np_data.size))
    # normalize
    std = float(np.std(np_data))
    if std > 0:
        np_data = (np_data - float(np.mean(np_data))) / (std + 1e-8)
    model_input = np_data.reshape(1, target_len, 1)
    start = datetime.utcnow()
    pred = inference.predict("arrhythmia", model_input)
    elapsed = (datetime.utcnow() - start).total_seconds()
    if "error" in pred:
        raise HTTPException(status_code=500, detail=pred["error"])
    raw_output = pred["result"].get("raw_output", [])
    top_idx = pred["result"].get("top_index")
    confidence = float(raw_output[top_idx]) if top_idx is not None and top_idx < len(raw_output) else None
    ecg_record = ECGRecord(
        patient_id=current_user.id,
        original_filename="arrhythmia_signal",
        file_path="",  # no physical file
        file_size=None,
        ai_prediction=f"Class_{top_idx}" if top_idx is not None else None,
        confidence_score=confidence,
        analysis_details={
            "model": "arrhythmia",
            "raw_output": raw_output,
            "top_index": top_idx
        },
        processing_time=elapsed,
    priority_level="normal",
    record_type="signal"
    )
    db.add(ecg_record)
    db.commit()
    db.refresh(ecg_record)
    logger.info({"event":"drift_stat","model":"arrhythmia","mean":float(np.mean(np_data)),"std":float(np.std(np_data))})
    return ecg_record

@router.post("/upload-heart-sound")
async def upload_heart_sound(
    data: List[float],
    current_user: User = Depends(get_current_patient_user),
    db: Session = Depends(get_db)
):
    """Upload processed heart sound features (length ~3000) for heart sound model analysis."""
    if not data or len(data) < 500:
        raise HTTPException(status_code=400, detail="Insufficient heart sound feature length")
    np_data = np.array(data, dtype=np.float32)
    target_len = 3000
    if np_data.size > target_len:
        np_data = np_data[:target_len]
    elif np_data.size < target_len:
        np_data = np.pad(np_data, (0, target_len - np_data.size))
    std = float(np.std(np_data))
    if std > 0:
        np_data = (np_data - float(np.mean(np_data))) / (std + 1e-8)
    model_input = np_data.reshape(1, target_len, 1)
    inference = get_inference()
    start = datetime.utcnow()
    pred = inference.predict("heart_sound", model_input)
    elapsed = (datetime.utcnow() - start).total_seconds()
    if "error" in pred:
        raise HTTPException(status_code=500, detail=pred["error"])
    raw_output = pred["result"].get("raw_output", [])
    top_idx = pred["result"].get("top_index")
    confidence = float(raw_output[top_idx]) if top_idx is not None and top_idx < len(raw_output) else None
    ecg_record = ECGRecord(
        patient_id=current_user.id,
        original_filename="heart_sound_features",
        file_path="",
        file_size=None,
        ai_prediction=f"Class_{top_idx}" if top_idx is not None else None,
        confidence_score=confidence,
        analysis_details={
            "model": "heart_sound",
            "raw_output": raw_output,
            "top_index": top_idx
        },
        processing_time=elapsed,
    priority_level="normal",
    record_type="heart_sound"
    )
    db.add(ecg_record)
    db.commit()
    db.refresh(ecg_record)
    logger.info({"event":"drift_stat","model":"heart_sound","mean":float(np.mean(np_data)),"std":float(np.std(np_data))})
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
    ecg_service = ECGService()
    ml_service = MLService()
    
    try:
        # Process ECG file
        processed_data = await ecg_service.process_ecg_file(ecg_record.file_path)
        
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
        if analysis_result['confidence'] > 0.8 and 'abnormal' in analysis_result['prediction'].lower():
            ecg_record.requires_immediate_attention = True
            ecg_record.priority_level = "high"
        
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
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Analysis failed: {str(e)}"
        )
@router.post("/analyze")
async def analyze_ecg(file: UploadFile = File(...), db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    # Save uploaded file
    save_path = f"ecg_images/{file.filename}"
    with open(save_path, "wb") as f:
        f.write(await file.read())

    # Load and preprocess the ECG signal or image here (convert to numpy array)
    ecg_signal = preprocess_ecg_image(save_path)  # implement separately

    # Run inference
    from app.ai_model.ecg_inference import ECGInference
    model = ECGInference()
    result = model.predict(ecg_signal)

    # Store result in DB (linked with user)
    ecg_record = ECGReport(
        user_id=current_user.id,
        file_path=save_path,
        result=result["class_index"],
        probabilities=result["probabilities"],
    )
    db.add(ecg_record)
    db.commit()

    return {"status": "success", "prediction": result}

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
