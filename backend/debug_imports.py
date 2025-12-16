import sys
import os

print(f"CWD: {os.getcwd()}")
print(f"Python: {sys.version}")

try:
    from app.main import app
    print("Success: import app.main")
except Exception as e:
    print(f"Error importing app.main: {e}")

try:
    from app.core.database import SessionLocal
    print("Success: import app.core.database")
except Exception as e:
    print(f"Error importing app.core.database: {e}")

try:
    from app.models.user import User
    print("Success: import app.models.user")
except Exception as e:
    print(f"Error importing app.models.user: {e}")
