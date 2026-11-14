"""
Script to create initial admin user for the application
"""
import sys
import os
from getpass import getpass

# Add the backend directory to the path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.user import User
from app.core.security import get_password_hash

def create_admin_user():
    """Create the initial admin user"""
    db = SessionLocal()
    
    try:
        admin_email = input("Local admin email: ").strip()
        admin_password = getpass("Local admin password (12+ characters): ")
        if '@' not in admin_email or len(admin_password) < 12:
            raise ValueError("Provide an email address and a password of at least 12 characters.")
        
        # Check if admin already exists
        existing_admin = db.query(User).filter(User.email == admin_email).first()
        
        if existing_admin:
            print(f"✅ Admin user already exists:")
            print(f"   Email: {existing_admin.email}")
            print(f"   ID: {existing_admin.id}")
            print(f"   Active: {existing_admin.is_active}")
            print(f"   Approved: {existing_admin.is_approved}")
            return
        
        # Create new admin user
        hashed_password = get_password_hash(admin_password)
        
        admin_user = User(
            email=admin_email,
            full_name="System Administrator",
            password_hash=hashed_password,
            user_type="admin",
            is_active=True,
            is_approved=True,
            is_verified=True
        )
        
        db.add(admin_user)
        db.commit()
        db.refresh(admin_user)
        
        print(f"✅ Admin user created successfully!")
        print(f"   Email: {admin_user.email}")
        print(f"   ID: {admin_user.id}")
        print(f"\n🔐 Login credentials:")
        
    except Exception as e:
        print(f"❌ Error creating admin user: {str(e)}")
        db.rollback()
        raise
    finally:
        db.close()

if __name__ == "__main__":
    create_admin_user()
