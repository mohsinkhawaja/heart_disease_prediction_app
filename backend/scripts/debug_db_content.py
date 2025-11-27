
import sys
import os
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

# Add the parent directory to sys.path to allow importing app modules
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.config import settings
from app.models.user import User
from app.models.ecg_record import ECGRecord
from app.models.complaint import Complaint
from app.models.feedback import Feedback

def verify_database_content():
    print("Connecting to database...")
    engine = create_engine(settings.DATABASE_URL)
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    db = SessionLocal()

    try:
        print("\n--- User Statistics ---")
        total_users = db.query(User).count()
        print(f"Total Users: {total_users}")
        
        patients = db.query(User).filter(User.user_type == 'patient').all()
        print(f"Patients: {len(patients)}")
        for p in patients:
            print(f"  - ID: {p.id}, Name: {p.full_name}, Email: {p.email}, Active: {p.is_active}")

        doctors = db.query(User).filter(User.user_type == 'doctor').all()
        print(f"Doctors: {len(doctors)}")
        for d in doctors:
            print(f"  - ID: {d.id}, Name: {d.full_name}, Email: {d.email}, Approved: {d.is_approved}, Verified: {d.is_verified}")

        admins = db.query(User).filter(User.user_type == 'admin').all()
        print(f"Admins: {len(admins)}")
        for a in admins:
            print(f"  - ID: {a.id}, Name: {a.full_name}, Email: {a.email}")

        print("\n--- ECG Statistics ---")
        total_ecg = db.query(ECGRecord).count()
        print(f"Total ECG Records: {total_ecg}")

        print("\n--- Complaint Statistics ---")
        total_complaints = db.query(Complaint).count()
        print(f"Total Complaints: {total_complaints}")
        
        complaints = db.query(Complaint).all()
        for c in complaints:
             print(f"  - ID: {c.id}, Status: {c.status}, Category: {c.category}")

        print("\n--- Feedback Statistics ---")
        total_feedback = db.query(Feedback).count()
        print(f"Total Feedback: {total_feedback}")

    except Exception as e:
        print(f"Error querying database: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    verify_database_content()
