"""
Check database connection and data
"""
import sys
import os

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

# Use the actual DATABASE_URL from .env
DATABASE_URL = "postgresql+psycopg2://postgres:password@localhost:5432/heart_disease_prediction_db"

print("=" * 70)
print("DATABASE CONNECTION TEST")
print("=" * 70)
print(f"\nDatabase: heart_disease_prediction_db")
print(f"Connecting to: localhost:5432")
print()

try:
    engine = create_engine(DATABASE_URL)
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    db = SessionLocal()
    
    print("✓ Database connection successful!")
    print()
    
    # Check if users table exists
    result = db.execute(text("SELECT COUNT(*) FROM users"))
    total_users = result.scalar()
    print(f"Total users in database: {total_users}")
    
    # Check patients
    result = db.execute(text("SELECT COUNT(*) FROM users WHERE user_type = 'patient'"))
    total_patients = result.scalar()
    print(f"  - Patients: {total_patients}")
    
    # Check doctors
    result = db.execute(text("SELECT COUNT(*) FROM users WHERE user_type = 'doctor'"))
    total_doctors = result.scalar()
    print(f"  - Doctors: {total_doctors}")
    
    # Check pending doctors
    result = db.execute(text("SELECT COUNT(*) FROM users WHERE user_type = 'doctor' AND is_approved = false"))
    pending_doctors = result.scalar()
    print(f"  - Pending doctors: {pending_doctors}")
    
    # Check admins
    result = db.execute(text("SELECT COUNT(*) FROM users WHERE user_type = 'admin'"))
    total_admins = result.scalar()
    print(f"  - Admins: {total_admins}")
    
    print()
    
    if total_users == 0:
        print("⚠ WARNING: Database is empty!")
        print("  You need to create users by registering through the app")
    else:
        print("✓ Database has data")
        
        # Show some user details
        print("\nUser details:")
        result = db.execute(text("SELECT id, email, full_name, user_type, is_approved FROM users LIMIT 5"))
        for row in result:
            print(f"  - ID: {row[0]}, Email: {row[1]}, Name: {row[2]}, Type: {row[3]}, Approved: {row[4]}")
    
    db.close()
    
except Exception as e:
    print(f"✗ Database connection failed!")
    print(f"Error: {e}")
    print()
    print("Possible issues:")
    print("  1. PostgreSQL is not running")
    print("  2. Database 'heart_disease_prediction_db' doesn't exist")
    print("  3. Wrong password or credentials")
    print()
    print("Solutions:")
    print("  1. Start PostgreSQL service")
    print("  2. Open pgAdmin and create database 'heart_disease_prediction_db'")
    print("  3. Run: alembic upgrade head")

print()
print("=" * 70)
