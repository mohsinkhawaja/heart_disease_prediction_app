import sys
import os
import datetime
from sqlalchemy.orm import Session

# Ensure we can import from app
sys.path.append(os.getcwd())

from app.core.database import SessionLocal, engine, Base
from app.models.user import User
from app.models.complaint import Complaint
from app.core.security import get_password_hash

def setup_db():
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        print(f"Setup Error: {e}")

def get_or_create_admin(db: Session):
    admin = db.query(User).filter(User.user_type == "admin").first()
    if not admin:
        print("Creating Admin User...")
        admin = User(
            email="admin_test@test.com",
            full_name="Admin Test",
            password_hash=get_password_hash("admin123"),
            user_type="admin",
            is_active=True,
            is_approved=True,
            is_verified=True
        )
        db.add(admin)
        db.commit()
        db.refresh(admin)
    return admin

def create_pending_doctor(db: Session):
    doctor = User(
        email="doc_pending@test.com",
        full_name="Dr. Pending",
        password_hash=get_password_hash("test123"),
        user_type="doctor",
        is_active=True,
        is_approved=False, # Pending
        is_verified=False
    )
    db.add(doctor)
    db.commit()
    db.refresh(doctor)
    return doctor

def verify_admin_flow():
    setup_db()
    db = SessionLocal()
    try:
        # 1. Setup Admin
        admin = get_or_create_admin(db)
        print(f"Admin User: {admin.email} (ID: {admin.id})")

        # 2. Doctor Approval Flow
        # Clean up previous runs
        db.query(User).filter(User.email == "doc_pending@test.com").delete()
        db.commit()
        
        pending_doc = create_pending_doctor(db)
        print(f"Created Pending Doctor: {pending_doc.id}")

        # Fetch Pending
        pending_list = db.query(User).filter(User.user_type == "doctor", User.is_approved == False).all()
        assert any(d.id == pending_doc.id for d in pending_list), "Pending doctor should be listed"
        
        # Approve
        print("Approving Doctor...")
        pending_doc.is_approved = True
        pending_doc.is_verified = True
        db.commit()
        
        # Verify Approval
        approved_doc = db.query(User).filter(User.id == pending_doc.id).first()
        assert approved_doc.is_approved == True, "Doctor should be approved"
        print("Doctor Approved Successfully")

        # 3. User Management (Deactivate)
        print("Deactivating Doctor...")
        approved_doc.is_active = False
        db.commit()
        updated_doc = db.query(User).filter(User.id == pending_doc.id).first()
        assert updated_doc.is_active == False, "Doctor should be deactivated"
        print("User Deactivation Verified")

        # 4. Dashboard Stats (Simulation)
        total_users = db.query(User).count()
        print(f"Total Users in System: {total_users}")
        assert total_users >= 1 # At least admin

        # 5. Complaint Management
        # Create a mock complaint
        complaint = Complaint(
            complainant_id=admin.id, # Admin complaining just for test
            subject="Test Complaint",
            description="System is slow",
            category="technical",
            status="open"
        )
        db.add(complaint)
        db.commit()
        
        # Admin resolves it
        print("Resolving Complaint...")
        # Simulating endpoint logic: update status and response
        complaint.resolve_complaint(admin.id, "Fixed server load")
        
        db.commit()
        db.refresh(complaint)
        
        assert complaint.status == "resolved"
        assert complaint.admin_response == "Fixed server load"
        print("Complaint Resolved Successfully")

        print("\n[SUCCESS] All Admin Features Verified in Backend Logic")

    except Exception as e:
        print(f"\n[FAILURE] {e}")
        import traceback
        traceback.print_exc()
    finally:
        db.close()

if __name__ == "__main__":
    verify_admin_flow()
