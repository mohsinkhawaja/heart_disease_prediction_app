# Frontend Setup and Testing Guide

## Quick Start

### 1. Update API Base URL (If Using Physical Device)

**File**: `frontend/lib/core/services/api_service.dart`

**Current Configuration** (Line 17-21):
```dart
static String baseUrl =
    kIsWeb
        ? 'http://localhost:8000'
        : (kDebugMode
            ? (Platform.isAndroid
                ? 'http://10.0.2.2:8000'  // Android Emulator ✅
                : 'http://localhost:8000')  // iOS Simulator ✅
            : 'https://your-production-url.com');
```

**For Physical Android Device**:
Replace `http://10.0.2.2:8000` with your computer's IP address:

```dart
? 'http://192.168.100.3:8000'  // Your computer's IP
```

**Your Computer's IP**: `192.168.100.3` (from ipconfig)

### 2. Install Dependencies

```bash
cd frontend
flutter pub get
```

### 3. Run the App

**Android Emulator**:
```bash
flutter run
```

**Physical Device** (after updating IP):
```bash
flutter run
```

**Web**:
```bash
flutter run -d chrome
```

## Complete Testing Workflow

### Test 1: Patient Registration & Login

**Steps**:
1. Launch the app
2. Click "Register" or "Sign Up"
3. Select "Patient" user type
4. Fill in details:
   - Email: `test.patient@example.com`
   - Password: `Test123!`
   - Full Name: `Test Patient`
   - Age: `35`
   - Gender: `Male`
   - Phone: `+1234567890`
5. Submit registration
6. Login with same credentials

**Expected Result**: 
- Registration successful
- Login successful
- Redirected to patient dashboard

### Test 2: ECG Upload & AI Analysis

**Steps**:
1. Login as patient
2. Navigate to "Upload ECG" or "New Analysis"
3. Select ECG image:
   - Use sample from `backend/ai_models/ecg_image_model/ecg_images/`
   - Or use camera/gallery
4. (Optional) Add symptoms: "Chest pain, shortness of breath"
5. (Optional) Add notes: "Felt dizzy this morning"
6. Click "Upload" or "Analyze"
7. Wait for AI analysis (should take < 2 seconds)
8. View results

**Expected Result**:
- Upload progress shown
- Analysis completes quickly
- Results display:
  - Prediction (e.g., "Normal", "Myocardial Infarction", etc.)
  - Confidence score (e.g., 95%)
  - Severity level (Normal, Mild, Moderate, Severe, Critical)
  - Medical description
  - Detailed recommendations
  - Priority level assigned

### Test 3: View ECG History

**Steps**:
1. Login as patient
2. Navigate to "My ECG Records" or "History"
3. View list of uploaded ECGs
4. Click on specific ECG to view details
5. Check analysis results, timestamps, status

**Expected Result**:
- All ECG records displayed
- Sorted by date (newest first)
- Can filter by status (pending/reviewed)
- Details page shows full analysis

### Test 4: Generate & Download Report

**Steps**:
1. Login as patient
2. View ECG record details
3. Click "Generate Report" or "Download Report"
4. Wait for PDF generation
5. Download and open PDF

**Expected Result**:
- PDF generated successfully
- Report contains:
  - Patient information
  - ECG image
  - AI analysis results
  - Recommendations
  - Disclaimer
  - Professional formatting

### Test 5: Doctor Registration & Approval

**Steps**:
1. Click "Register" → Select "Doctor"
2. Fill in details:
   - Email: `test.doctor@example.com`
   - Password: `Test123!`
   - Full Name: `Dr. Test Cardiologist`
   - Specialization: `Cardiology`
   - License Number: `DOC123456`
   - Years of Experience: `10`
   - Education: `MD from Medical University`
3. Submit registration
4. Note: "Pending admin approval" message

**Admin Approval**:
1. Create admin user (via backend):
   ```bash
   curl -X POST http://localhost:8000/api/admin/create-initial-user
   ```
2. Login as admin:
   - Email: `admin@example.com`
   - Password: `Admin123!`
3. Navigate to "Pending Doctors"
4. Approve the doctor

**Doctor Login**:
1. Logout from admin
2. Login as doctor
3. Access doctor dashboard

**Expected Result**:
- Doctor registered successfully
- Admin can approve doctor
- Doctor can access doctor features after approval

### Test 6: Doctor Review Workflow

**Steps**:
1. Login as doctor
2. View "Pending Reviews" or "ECG Queue"
3. Select an ECG to review
4. View AI analysis
5. Add doctor's diagnosis
6. Add comments
7. Add recommendations
8. (Optional) Create prescription
9. Mark as reviewed

**Expected Result**:
- Pending ECGs displayed by priority
- Urgent cases shown first
- Can view AI analysis
- Can add doctor review
- Can create prescription
- ECG marked as reviewed

### Test 7: Prescription Creation

**Steps**:
1. Login as doctor
2. Review an ECG
3. Click "Create Prescription"
4. Fill in:
   - Diagnosis: "Mild arrhythmia"
   - Medications:
     - Name: "Aspirin"
     - Dosage: "100mg"
     - Frequency: "Once daily"
     - Duration: "30 days"
   - Instructions: "Take with food"
   - Lifestyle recommendations: "Regular exercise, reduce stress"
5. Submit prescription

**Expected Result**:
- Prescription created successfully
- Linked to ECG record
- Patient can view prescription
- Can generate prescription PDF

### Test 8: Admin Dashboard

**Steps**:
1. Login as admin
2. View dashboard statistics:
   - Total users
   - Total patients
   - Total doctors
   - Pending doctor approvals
   - Total ECG records
   - Pending reviews
   - Urgent cases
3. Navigate to "Manage Users"
4. View all users
5. Activate/deactivate users
6. Delete users (if needed)

**Expected Result**:
- Dashboard shows accurate statistics
- Can manage all users
- Can approve/reject doctors
- Can view system health

## API Endpoints Being Used

### Authentication
- ✅ `POST /api/auth/register` - User registration
- ✅ `POST /api/auth/login` - User login
- ✅ `GET /api/auth/me` - Get current user
- ✅ `PUT /api/auth/me` - Update profile

### Patient Workflow
- ✅ `POST /api/ecg/upload` - Upload ECG image
- ✅ `POST /api/ecg/analyze/{record_id}` - Analyze ECG with AI
- ✅ `GET /api/ecg/records` - List ECG records
- ✅ `GET /api/ecg/records/{id}` - Get specific record
- ✅ `POST /api/ecg/records/{id}/generate-report` - Generate PDF report
- ✅ `GET /api/ecg/reports/{id}/download` - Download report
- ✅ `GET /api/patient/dashboard/stats` - Patient dashboard stats
- ✅ `POST /api/patient/complaints` - Submit complaint
- ✅ `POST /api/patient/feedback` - Submit feedback

### Doctor Workflow
- ✅ `GET /api/doctor/dashboard/stats` - Doctor dashboard stats
- ✅ `GET /api/doctor/ecg-records/pending` - Pending ECG reviews
- ✅ `PUT /api/doctor/ecg-records/{id}/review` - Add doctor review
- ✅ `POST /api/doctor/prescriptions` - Create prescription
- ✅ `GET /api/doctor/patients` - Get assigned patients

### Admin Workflow
- ✅ `GET /api/admin/dashboard/stats` - Admin dashboard stats
- ✅ `GET /api/admin/users` - List all users
- ✅ `GET /api/admin/doctors/pending` - Pending doctor approvals
- ✅ `PUT /api/admin/doctors/{id}/approve` - Approve doctor
- ✅ `PUT /api/admin/doctors/{id}/reject` - Reject doctor

## Troubleshooting

### Issue 1: Cannot Connect to Backend

**Symptoms**: "Network error", "Connection refused"

**Solutions**:
1. **Check backend is running**:
   ```bash
   # Should see: Uvicorn running on http://127.0.0.1:8000
   ```

2. **For Android Emulator**: Use `http://10.0.2.2:8000` (already configured)

3. **For Physical Device**:
   - Find your computer's IP: `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
   - Update `api_service.dart` with your IP
   - Ensure phone and computer are on same WiFi network
   - Disable firewall or allow port 8000

4. **Test backend connectivity**:
   ```bash
   curl http://localhost:8000/health
   # Should return: {"status":"healthy"}
   ```

### Issue 2: Android Cleartext Traffic Error

**Error**: "Cleartext HTTP traffic not permitted"

**Solution**: Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<application
    android:usesCleartextTraffic="true"
    ...>
```

### Issue 3: File Upload Fails

**Symptoms**: "File too large", "Upload failed"

**Solutions**:
1. Check file size (max 10MB)
2. Check file format (JPG, PNG, PDF only)
3. Check backend logs for errors
4. Ensure `UPLOAD_DIR` exists and is writable

### Issue 4: AI Model Not Loading

**Symptoms**: "Model not available", "Prediction failed"

**Solutions**:
1. Check backend logs:
   ```bash
   # Should see: "ECG predictor loaded successfully"
   ```
2. Verify model file exists:
   ```bash
   ls backend/ai_models/ecg_image_model/resnet18_ecg_finetuned_simple.pth
   ```
3. Check PyTorch installation:
   ```bash
   pip list | grep torch
   ```

### Issue 5: Token Expired

**Symptoms**: "Unauthorized", "Token expired"

**Solutions**:
1. Login again
2. Implement token refresh (already in API service)
3. Check token expiration time (default: 30 minutes)

## Performance Expectations

- **App Launch**: < 3 seconds
- **Login**: < 1 second
- **ECG Upload**: 2-5 seconds (depends on file size)
- **AI Analysis**: < 2 seconds
- **Report Generation**: 3-5 seconds
- **Report Download**: 1-2 seconds

## Network Configuration

### For Development

**Backend**: `http://127.0.0.1:8000`

**Frontend**:
- Web: `http://localhost:8000`
- Android Emulator: `http://10.0.2.2:8000`
- iOS Simulator: `http://localhost:8000`
- Physical Device: `http://192.168.100.3:8000` (your computer's IP)

### For Production

1. Deploy backend to cloud (AWS, Google Cloud, Azure, etc.)
2. Get production URL (e.g., `https://api.heartcare.com`)
3. Update `api_service.dart`:
   ```dart
   : 'https://api.heartcare.com'
   ```
4. Enable HTTPS
5. Configure CORS for production domain
6. Update Firebase configuration
7. Build release APK/IPA

## Next Steps

1. ✅ Test patient workflow end-to-end
2. ✅ Test doctor workflow
3. ✅ Test admin features
4. 🔄 Polish UI/UX based on testing
5. 🔄 Add error handling for edge cases
6. 🔄 Implement push notifications
7. 🔄 Add real-time updates (WebSocket)
8. 🔄 Deploy to production

## Success Criteria

✅ **Patient Can**:
- Register and login
- Upload ECG images
- Get AI analysis within 2 seconds
- View detailed results and recommendations
- Generate and download PDF reports
- View ECG history
- Submit complaints and feedback

✅ **Doctor Can**:
- Register and get approved by admin
- View pending ECG reviews (sorted by priority)
- Add diagnosis and comments
- Create prescriptions
- Generate final reports
- View assigned patients

✅ **Admin Can**:
- Approve/reject doctor registrations
- Manage all users
- View system statistics
- Handle complaints
- Monitor system health

---

**Status**: Backend fully implemented ✅ | Frontend ready for testing ✅
