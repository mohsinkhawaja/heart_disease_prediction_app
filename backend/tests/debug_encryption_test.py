import sys
import os

# Ensure backend dir is in path
sys.path.append(os.getcwd())

try:
    from app.core.database import SessionLocal, engine, Base
    from app.models.user import User
    from app.core.security import get_password_hash
    from sqlalchemy.orm import Session
except ImportError as e:
    print(f"Import Error: {e}")
    sys.exit(1)

def create_patient(email="p_standalone@test.com"):
    print("Creating tables...")
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        print(f"Error creating tables: {e}")
        return None

    db = SessionLocal()
    try:
        # Check if user exists
        existing = db.query(User).filter(User.email == email).first()
        if existing:
            print("User already exists, updating...")
            existing.medical_history = "Hypertension"
            db.commit()
            db.refresh(existing)
            return existing

        print("Creating new user...")
        user = User(
            email=email, 
            full_name="Patient Standalone", 
            password_hash=get_password_hash("Passw0rd!"), 
            user_type="patient", 
            is_active=True, 
            is_approved=True, 
            is_verified=True
        )
        user.medical_history = "Hypertension"
        db.add(user)
        db.commit()
        db.refresh(user)
        print(f"User created: {user.id}")
        return user
    except Exception as e:
        print(f"DB Error: {e}")
        db.rollback()
        return None
    finally:
        db.close()

def test_medical_history_encrypted():
    print("Testing encryption...")
    u = create_patient()
    if not u:
        print("Skipping encryption test due to user creation failure")
        return

    db = SessionLocal()
    try:
        raw = db.query(User).filter(User.id == u.id).first()
        # Access underlying column if possible. SQLAlchemy models usually hide it.
        # But we can check if the raw DB value is different from "Hypertension"
        # Since we use TypeDecorator or property, accessing attribute gives decrypted value.
        
        print(f"Decrypted value: {raw.medical_history}")
        
        # To see raw value, we might need a raw SQL query
        from sqlalchemy import text
        result = db.execute(text(f"SELECT medical_history FROM users WHERE id = {u.id}")).scalar()
        print(f"Raw DB value: {result}")
        
        if result != "Hypertension":
            print("SUCCESS: Data is encrypted in DB")
        else:
            print("FAILURE: Data is stored as plaintext")
            
    except Exception as e:
        print(f"Test Error: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    test_medical_history_encrypted()
