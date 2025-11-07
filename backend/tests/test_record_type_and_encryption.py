from fastapi.testclient import TestClient
from app.main import app
from app.core.database import SessionLocal
from app.models.user import User
from app.core.security import get_password_hash

client = TestClient(app)

def create_patient(email="p@test.com"):
    db = SessionLocal()
    user = User(email=email, full_name="Patient One", password_hash=get_password_hash("Passw0rd!"), user_type="patient", is_active=True, is_approved=True, is_verified=True)
    user.medical_history = "Hypertension"
    db.add(user)
    db.commit()
    db.refresh(user)
    db.close()
    return user

def test_medical_history_encrypted():
    u = create_patient()
    db = SessionLocal()
    raw = db.query(User).filter(User.id==u.id).first()
    # Access underlying column
    assert raw._medical_history != "Hypertension"
    assert raw.medical_history == "Hypertension"
    db.close()
