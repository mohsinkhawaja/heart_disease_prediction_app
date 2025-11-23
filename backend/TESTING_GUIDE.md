# Backend Setup and Testing Guide

## Quick Start

### 1. Install Dependencies

```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Start the Backend Server

```bash
uvicorn app.main:app --reload
```

The server will start on `http://127.0.0.1:8000`

### 3. Test the API

Open your browser and navigate to:
- **API Documentation**: http://127.0.0.1:8000/docs
- **Alternative Docs**: http://127.0.0.1:8000/redoc
- **Health Check**: http://127.0.0.1:8000/health
- **Model Status**: http://127.0.0.1:8000/api/ecg/model-status

## Testing ECG Analysis

### Step 1: Create a Test User (Patient)

Use the Swagger UI at http://127.0.0.1:8000/docs

1. Go to `POST /api/auth/register`
2. Click "Try it out"
3. Enter:
```json
{
  "email": "patient@test.com",
  "password": "test123",
  "full_name": "Test Patient",
  "user_type": "patient",
  "age": 35,
  "gender": "male"
}
```
4. Click "Execute"

### Step 2: Login

1. Go to `POST /api/auth/login`
2. Enter credentials:
```json
{
  "email": "patient@test.com",
  "password": "test123"
}
```
3. Copy the `access_token` from the response

### Step 3: Authorize

1. Click the "Authorize" button at the top of Swagger UI
2. Enter: `Bearer <your_access_token>`
3. Click "Authorize"

### Step 4: Upload ECG Image

1. Go to `POST /api/ecg/upload`
2. Click "Try it out"
3. Upload an ECG image from `backend/ai_models/ecg_image_model/ecg_images/`
4. Add optional symptoms and notes
5. Click "Execute"
6. Note the `id` from the response

### Step 5: Analyze ECG

1. Go to `POST /api/ecg/analyze/{record_id}`
2. Enter the record ID from step 4
3. Click "Execute"
4. Review the AI analysis results:
   - Prediction (one of 6 cardiac conditions)
   - Confidence score
   - Severity level
   - Medical recommendations

## Expected Response

```json
{
  "prediction": "Normal",
  "confidence": 0.95,
  "details": {
    "top_predictions": [
      {
        "condition": "Normal",
        "probability": 0.95,
        "confidence_level": "very_high"
      }
    ],
    "severity": "normal",
    "medical_description": "Normal sinus rhythm with no abnormalities detected"
  },
  "processing_time": 0.234,
  "recommendations": [
    "✅ ECG appears normal - maintain regular heart health monitoring",
    "Continue routine monitoring",
    ...
  ]
}
```

## Supported Cardiac Conditions

The AI model can detect 6 conditions:

| Condition | Description | Severity |
|-----------|-------------|----------|
| Normal | Normal sinus rhythm | Normal |
| Myocardial Infarction | Heart attack | Critical |
| Ventricular Ectopic | Premature ventricular contractions | Severe |
| Supraventricular Ectopic | Premature atrial contractions | Moderate |
| Fusion Beat | Mixed cardiac activity | Moderate |
| Unclassifiable | Requires expert review | Moderate |

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `POST /api/auth/refresh` - Refresh access token

### ECG Analysis
- `POST /api/ecg/upload` - Upload ECG image
- `POST /api/ecg/analyze/{record_id}` - Analyze ECG with AI
- `GET /api/ecg/records` - List all ECG records
- `GET /api/ecg/records/{record_id}` - Get specific record
- `GET /api/ecg/model-status` - Check AI model status

### Patient
- `GET /api/patient/profile` - Get patient profile
- `PUT /api/patient/profile` - Update patient profile
- `GET /api/patient/ecg-records` - Get patient's ECG records

### Doctor (To be implemented)
- `GET /api/doctor/pending-cases` - Get pending ECG reviews
- `POST /api/doctor/accept-case/{record_id}` - Accept case for review
- `POST /api/doctor/review/{record_id}` - Add doctor review
- `POST /api/doctor/prescription/{record_id}` - Create prescription

### Admin (To be implemented)
- `GET /api/admin/users` - List all users
- `POST /api/admin/approve-doctor/{user_id}` - Approve doctor registration
- `GET /api/admin/complaints` - View complaints

## Troubleshooting

### Model Not Loading

If you see "ECG predictor not available":
1. Check that PyTorch is installed: `pip list | grep torch`
2. Verify model file exists: `backend/ai_models/ecg_image_model/resnet18_ecg_finetuned_simple.pth`
3. Check server logs for detailed error messages

### Database Errors

If you get database errors:
1. The app uses SQLite by default (`ecg_analysis.db`)
2. For PostgreSQL, update the `.env` file with your database credentials
3. Run migrations: `alembic upgrade head`

### Import Errors

If you get import errors:
1. Make sure you're in the virtual environment
2. Reinstall dependencies: `pip install -r requirements.txt`
3. Check Python version: `python --version` (should be 3.10+)

## Next Steps

After testing the AI model:

1. **Complete Doctor Workflow**
   - Implement pending cases queue
   - Add doctor review functionality
   - Create prescription generation

2. **Report Generation**
   - Preliminary report (AI only)
   - Final report (AI + Doctor review)
   - PDF generation with signatures

3. **Admin Features**
   - Doctor approval system
   - User management
   - Complaint handling

4. **Frontend Integration**
   - Connect Flutter app to backend API
   - Test complete patient workflow
   - Test doctor workflow
   - Deploy to production

## Performance Expectations

- **Model Loading**: ~2-3 seconds on first request
- **Inference Time**: < 1 second per ECG
- **Memory Usage**: ~200-300MB
- **Concurrent Requests**: Handles multiple simultaneous analyses

## Security Notes

- Always use HTTPS in production
- Update SECRET_KEY in `.env` file
- Enable proper CORS origins (currently set to "*")
- Implement rate limiting for production
- Add input validation and sanitization
- Use secure password hashing (already implemented with bcrypt)
