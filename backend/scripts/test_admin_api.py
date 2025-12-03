"""
Test admin API endpoints directly
"""
import requests
import json

BASE_URL = "http://localhost:8000"

print("=" * 70)
print("TESTING ADMIN API ENDPOINTS")
print("=" * 70)

# Step 1: Login as admin
print("\n1. Logging in as admin...")
login_response = requests.post(
    f"{BASE_URL}/api/auth/login",
    json={"email": "admin@example.com", "password": "Admin123!"}
)

if login_response.status_code != 200:
    print(f"✗ Login failed: {login_response.status_code}")
    print(f"Response: {login_response.text}")
    exit(1)

login_data = login_response.json()
token = login_data.get("access_token")
print(f"✓ Login successful! Token: {token[:20]}...")

# Step 2: Test /api/admin/users endpoint
print("\n2. Testing /api/admin/users endpoint...")
headers = {"Authorization": f"Bearer {token}"}
users_response = requests.get(
    f"{BASE_URL}/api/admin/users?skip=0&limit=100",
    headers=headers
)

print(f"Status Code: {users_response.status_code}")
if users_response.status_code == 200:
    users_data = users_response.json()
    print(f"✓ Success! Response type: {type(users_data)}")
    print(f"Number of users: {len(users_data) if isinstance(users_data, list) else 'Not a list'}")
    if isinstance(users_data, list) and len(users_data) > 0:
        print(f"\nFirst user:")
        print(json.dumps(users_data[0], indent=2))
    else:
        print(f"\nFull response:")
        print(json.dumps(users_data, indent=2))
else:
    print(f"✗ Failed: {users_response.text}")

# Step 3: Test /api/admin/doctors/pending endpoint
print("\n3. Testing /api/admin/doctors/pending endpoint...")
doctors_response = requests.get(
    f"{BASE_URL}/api/admin/doctors/pending",
    headers=headers
)

print(f"Status Code: {doctors_response.status_code}")
if doctors_response.status_code == 200:
    doctors_data = doctors_response.json()
    print(f"✓ Success! Response type: {type(doctors_data)}")
    print(f"Number of pending doctors: {len(doctors_data) if isinstance(doctors_data, list) else 'Not a list'}")
    if isinstance(doctors_data, list) and len(doctors_data) > 0:
        print(f"\nFirst doctor:")
        print(json.dumps(doctors_data[0], indent=2))
    else:
        print(f"\nFull response:")
        print(json.dumps(doctors_data, indent=2))
else:
    print(f"✗ Failed: {doctors_response.text}")

# Step 4: Test /api/admin/dashboard/stats endpoint
print("\n4. Testing /api/admin/dashboard/stats endpoint...")
stats_response = requests.get(
    f"{BASE_URL}/api/admin/dashboard/stats",
    headers=headers
)

print(f"Status Code: {stats_response.status_code}")
if stats_response.status_code == 200:
    stats_data = stats_response.json()
    print(f"✓ Success!")
    print(json.dumps(stats_data, indent=2))
else:
    print(f"✗ Failed: {stats_response.text}")

print("\n" + "=" * 70)
