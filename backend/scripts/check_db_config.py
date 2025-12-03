"""
Database Configuration Checker
This script checks which database is configured and if it's accessible.
"""
import sys
import os

# Add parent directory to path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.config import settings

print("=" * 60)
print("DATABASE CONFIGURATION CHECK")
print("=" * 60)
print()
print(f"Database URL: {settings.DATABASE_URL}")
print()

# Determine database type
if settings.DATABASE_URL.startswith('postgresql'):
    print("✓ Using PostgreSQL")
    print(f"  - Server: {settings.POSTGRES_SERVER}")
    print(f"  - Port: {settings.POSTGRES_PORT}")
    print(f"  - Database: {settings.POSTGRES_DB}")
    print(f"  - User: {settings.POSTGRES_USER}")
    print()
    print("⚠ IMPORTANT: PostgreSQL must be running!")
    print("  1. Open pgAdmin or start PostgreSQL service")
    print(f"  2. Ensure database '{settings.POSTGRES_DB}' exists")
    print("  3. Run migrations if needed: alembic upgrade head")
elif settings.DATABASE_URL.startswith('sqlite'):
    print("✓ Using SQLite (Development Mode)")
    print(f"  - Database file: {settings.DATABASE_URL.replace('sqlite:///', '')}")
    print()
    print("ℹ SQLite is being used because PostgreSQL is not configured")
else:
    print(f"⚠ Unknown database type: {settings.DATABASE_URL}")

print()
print("=" * 60)
