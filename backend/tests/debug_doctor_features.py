import sys
import os
import datetime
from sqlalchemy.orm import Session

# Ensure we can import from app
sys.path.append(os.getcwd())

from app.core.database import SessionLocal, engine, Base
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.prescription import Prescription
from app.core.security import get_password_hash

def setup_db():
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        print(f"Setup Error: {e}")

def get_or_create_user(db: Session, email, role, name):
    user = db.query(User).filter(User.email == email).first()
    if not user:
        print(f"Creating {role}: {email}")
        user = User(
            email=email,
            full_name=name,
            password_hash=get_password_hash("test1234"),
            user_type=role,
            is_active=True,
            is_approved=True,
            is_verified=True
        )
        db.add(user)
        db.commit()
        db.refresh(user)
    return user

def create_mock_ecg(db: Session, patient_id):
    ecg = ECGRecord(
        patient_id=patient_id,
        file_path="mock/path.png",
        original_filename="test_ecg.png",
        file_size=1024,
        upload_timestamp=datetime.datetime.utcnow(),
        ai_prediction="Normal",
        confidence_score=0.98,
        is_reviewed=False,
        priority_level="normal"
    )
    db.add(ecg)
    db.commit()
    db.refresh(ecg)
    print(f"Created Mock ECG: {ecg.id}")
    return ecg

def verify_doctor_flow():
    setup_db()
    db = SessionLocal()
    try:
        # 1. Setup Users
        doctor = get_or_create_user(db, "doc_test@test.com", "doctor", "Dr. Test")
        patient = get_or_create_user(db, "pat_test@test.com", "patient", "Patient Test")

        # 2. Patient Uploads ECG
        ecg = create_mock_ecg(db, patient.id)
        
        # 3. Doctor Fetches Pending Reviews
        pending = db.query(ECGRecord).filter(ECGRecord.is_reviewed == False).all()
        print(f"Pending Reviews Count: {len(pending)}")
        assert any(p.id == ecg.id for p in pending), "New ECG should be pending"

        # 4. Doctor Reviews ECG
        print("Doctor reviewing ECG...")
        ecg.mark_as_reviewed(
            doctor_id=doctor.id, # Corrected argument name
            diagnosis="Sinus Rhythm",
            comments="Looks good",
            recommendations="Check again in 1 year"
        )
        db.commit()
        db.refresh(ecg)
        
        assert ecg.is_reviewed == True
        assert ecg.reviewed_by_id == doctor.id
        print("ECG Reviewed Successfully")

        # 5. Doctor Creates Prescription
        print("Doctor creating prescription...")
        presc = Prescription(
            doctor_id=doctor.id,
            patient_id=patient.id,
            diagnosis="Healthy",
            medications=[{"name": "Vitamin C", "dosage": "500mg"}],
            instructions="Take daily"
        )
        db.add(presc)
        db.commit()
        print(f"Prescription Created: {presc.id}")

        # 6. Verify Dashboard Stats
        # Simple query to mock what the endpoint does
        my_reviews = db.query(ECGRecord).filter(ECGRecord.reviewed_by_id == doctor.id).count()
        print(f"Doctor Total Reviews: {my_reviews}")
        assert my_reviews >= 1

        print("\n[SUCCESS] All Doctor Features Verified in Backend Logic")

    except Exception as e:
        print(f"\n[FAILURE] {e}")
        import traceback
        traceback.print_exc()
    finally:
        db.close()

if __name__ == "__main__":
    verify_doctor_flow()
