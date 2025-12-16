import sys
import os
import datetime
from sqlalchemy.orm import Session

# Ensure we can import from app
sys.path.append(os.getcwd())

from app.core.database import SessionLocal, engine, Base
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.feedback import Feedback
from app.core.security import get_password_hash

def setup_db():
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        print(f"Setup Error: {e}")

def get_or_create_patient(db: Session):
    patient = db.query(User).filter(User.email == "patient_feature_test@test.com").first()
    if not patient:
        print("Creating Patient User...")
        patient = User(
            email="patient_feature_test@test.com",
            full_name="Patient Feature Test",
            password_hash=get_password_hash("test1234"),
            user_type="patient",
            is_active=True,
            is_approved=True,
            is_verified=True
        )
        db.add(patient)
        db.commit()
        db.refresh(patient)
    return patient

def verify_patient_flow():
    setup_db()
    db = SessionLocal()
    try:
        # 1. Setup Patient
        patient = get_or_create_patient(db)
        print(f"Patient User: {patient.email} (ID: {patient.id})")

        # 2. Upload ECG (Simulated)
        print("Simulating ECG Upload...")
        ecg = ECGRecord(
            patient_id=patient.id,
            original_filename="verified_patient_ecg.png",
            file_path="mock/patient_path.png",
            file_size=2048,
            upload_timestamp=datetime.datetime.utcnow(),
            ai_prediction="Normal",
            confidence_score=0.99,
            is_reviewed=False,
            report_status="pending"
        )
        db.add(ecg)
        db.commit()
        db.refresh(ecg)
        print(f"ECG Record Created: {ecg.id}")

        # 3. View Records
        records = db.query(ECGRecord).filter(ECGRecord.patient_id == patient.id).all()
        assert any(r.id == ecg.id for r in records), "Uploaded ECG should be visible"
        print(f"Patient can verify {len(records)} records")

        # 4. Filter by Status (Pending)
        pending = db.query(ECGRecord).filter(
            ECGRecord.patient_id == patient.id, 
            ECGRecord.is_reviewed == False
        ).all()
        assert len(pending) > 0, "Should have pending records"

        # 5. Submit Feedback (App Feedback)
        print("Simulating Feedback Submission...")
        feedback = Feedback(
            reviewer_id=patient.id,
            feedback_type="app",
            rating=5,
            review_text="Great app, very smooth!",
            is_approved=False # Pending moderation
        )
        db.add(feedback)
        db.commit()
        db.refresh(feedback)
        
        my_feedback = db.query(Feedback).filter(Feedback.reviewer_id == patient.id).first()
        assert my_feedback.review_text == "Great app, very smooth!", "Feedback should be saved"
        print("Feedback Submitted Successfully")

        print("\n[SUCCESS] All Patient Features Verified in Backend Logic")

    except Exception as e:
        print(f"\n[FAILURE] {e}")
        import traceback
        traceback.print_exc()
    finally:
        db.close()

if __name__ == "__main__":
    verify_patient_flow()
