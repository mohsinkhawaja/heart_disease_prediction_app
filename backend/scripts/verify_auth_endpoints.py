import requests
import time
import sys

BASE_URL = "http://localhost:8000"

def print_result(test_name, success, message=""):
    status = "✅ PASS" if success else "❌ FAIL"
    print(f"{status} - {test_name}")
    if message:
        print(f"   {message}")

def verify_auth_endpoints():
    print("🚀 Starting Backend Auth Verification (New Endpoints)...")
    
    # 1. Register Patient
    timestamp = int(time.time())
    patient_email = f"test.patient.{timestamp}@example.com"
    patient_password = "TestPassword123!"
    
    patient_data = {
        "email": patient_email,
        "password": patient_password,
        "full_name": "Test Patient",
        "phone": "+1234567890",
        "user_type": "patient",
        "date_of_birth": "1990-01-01",
        "gender": "male",
        "emergency_contact": "+1234567891"
    }
    
    try:
        # Using specific patient registration endpoint
        resp = requests.post(f"{BASE_URL}/api/auth/register/patient", json=patient_data)
        if resp.status_code == 200:
            print_result("Register Patient (/api/auth/register/patient)", True)
        else:
            print_result("Register Patient", False, f"Status: {resp.status_code}, Body: {resp.text}")
    except Exception as e:
        print_result("Register Patient", False, str(e))
        return

    # 2. Login Patient
    try:
        login_data = {"email": patient_email, "password": patient_password}
        # Using specific patient login endpoint
        resp = requests.post(f"{BASE_URL}/api/auth/login/patient", json=login_data)
        if resp.status_code == 200 and "access_token" in resp.json():
            print_result("Login Patient (/api/auth/login/patient)", True)
        else:
            print_result("Login Patient", False, f"Status: {resp.status_code}, Body: {resp.text}")
    except Exception as e:
        print_result("Login Patient", False, str(e))

    # 3. Register Doctor
    doctor_email = f"test.doctor.{timestamp}@example.com"
    doctor_password = "TestPassword123!"
    
    doctor_data = {
        "email": doctor_email,
        "password": doctor_password,
        "full_name": "Dr. Test Doctor",
        "phone": "+1234567892",
        "user_type": "doctor",
        "specialization": "Cardiology",
        "license_number": f"DOC{timestamp}",
        "years_experience": 5,
        "education": "MD"
    }
    
    try:
        # Using specific doctor registration endpoint
        resp = requests.post(f"{BASE_URL}/api/auth/register/doctor", json=doctor_data)
        if resp.status_code == 200:
            print_result("Register Doctor (/api/auth/register/doctor)", True)
        else:
            print_result("Register Doctor", False, f"Status: {resp.status_code}, Body: {resp.text}")
    except Exception as e:
        print_result("Register Doctor", False, str(e))
        return

    # 4. Login Doctor (Should fail with pending approval)
    try:
        login_data = {"email": doctor_email, "password": doctor_password}
        # Using specific doctor login endpoint
        resp = requests.post(f"{BASE_URL}/api/auth/login/doctor", json=login_data)
        
        if resp.status_code == 403:
            print_result("Login Doctor (Pending Approval)", True, "Correctly rejected unapproved doctor")
        elif resp.status_code == 200:
            print_result("Login Doctor (Pending Approval)", False, "FAIL: Unapproved doctor was allowed to login!")
        else:
            print_result("Login Doctor (Pending Approval)", False, f"Unexpected status: {resp.status_code}, Body: {resp.text}")
            
    except Exception as e:
        print_result("Login Doctor (Pending Approval)", False, str(e))

if __name__ == "__main__":
    verify_auth_endpoints()
