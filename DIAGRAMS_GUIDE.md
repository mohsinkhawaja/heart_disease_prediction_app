# UML Diagrams - Quick Reference Guide

## Diagram Overview

This document contains 7 comprehensive UML diagrams for the Heart Disease Prediction App:

1. **Use Case Diagram** - Shows all user interactions
2. **UML Class Diagram** - Shows object-oriented structure
3. **Entity Relationship Diagram (ERD)** - Shows database schema
4. **Sequence Diagram (Patient)** - Shows ECG upload workflow
5. **Sequence Diagram (Doctor)** - Shows review workflow
6. **Component Diagram** - Shows system architecture
7. **Deployment Diagram** - Shows physical deployment

## How to View the Diagrams

### Option 1: GitHub/GitLab
1. Push the `uml_diagrams.md` file to your repository
2. View it on GitHub/GitLab (they render Mermaid diagrams automatically)

### Option 2: VS Code
1. Install "Markdown Preview Mermaid Support" extension
2. Open `uml_diagrams.md`
3. Press `Ctrl+Shift+V` to preview

### Option 3: Online Mermaid Editor
1. Go to https://mermaid.live/
2. Copy the Mermaid code from `uml_diagrams.md`
3. Paste and view the rendered diagram

### Option 4: Export as Images
Use the Mermaid CLI to export as PNG/SVG:
```bash
npm install -g @mermaid-js/mermaid-cli
mmdc -i uml_diagrams.md -o diagrams.pdf
```

## Key Highlights

### Use Case Diagram
- **3 Main Actors**: Patient, Doctor, Admin
- **1 System Actor**: AI System
- **28 Use Cases** total
- Shows includes/extends relationships

### Class Diagram
- **8 Core Models**: User, Patient, Doctor, Admin, ECGRecord, Prescription, Complaint, Feedback
- **4 Service Classes**: ECGPredictor, MLService, PDFService, AuthService
- **4 Controller Classes**: ECGController, DoctorController, PatientController, AdminController
- Shows inheritance, composition, and associations

### ERD
- **5 Main Tables**: USERS, ECG_RECORDS, PRESCRIPTIONS, COMPLAINTS, FEEDBACK
- Shows all foreign key relationships
- Includes cardinalities (1:1, 1:N, N:M)
- Lists all attributes with data types

### Sequence Diagrams
- **Patient Flow**: 11 steps from upload to report download
- **Doctor Flow**: 9 steps from login to final report
- Shows interactions between all components

### Component Diagram
- **Frontend Layer**: Flutter UI, API Service, State Management
- **Backend Layers**: API, Service, AI, Data
- **External Services**: Firebase, File Storage
- Shows component dependencies

### Deployment Diagram
- **Client Devices**: Android, iOS, Web
- **Cloud Infrastructure**: Application Server, AI Services, Data Storage
- Shows network protocols and ports

## Database Schema Summary

### USERS Table
- Stores all user types (patient, doctor, admin)
- Contains role-specific fields
- Primary authentication table

### ECG_RECORDS Table
- Stores uploaded ECG images
- Contains AI analysis results
- Links to patient and reviewing doctor

### PRESCRIPTIONS Table
- Created by doctors
- Links to patient and ECG record
- Contains medications and instructions

### COMPLAINTS Table
- Submitted by patients
- Resolved by admins
- Tracks complaint lifecycle

### FEEDBACK Table
- Given by patients to doctors
- Moderated by admins
- Used for doctor ratings

## Relationships Summary

```
USERS (Patient) 1 ──── N ECG_RECORDS
USERS (Doctor) 1 ──── N ECG_RECORDS (reviews)
USERS (Patient) 1 ──── N PRESCRIPTIONS
USERS (Doctor) 1 ──── N PRESCRIPTIONS (creates)
ECG_RECORDS 1 ──── 0..1 PRESCRIPTIONS
USERS 1 ──── N COMPLAINTS (submits)
USERS 1 ──── N FEEDBACK (gives/receives)
```

## System Architecture Summary

### Frontend (Flutter)
- **UI Layer**: Material Design widgets
- **State Management**: GetX
- **API Communication**: HTTP client
- **Local Storage**: SQLite, Shared Preferences

### Backend (FastAPI)
- **API Layer**: RESTful endpoints
- **Service Layer**: Business logic
- **AI Layer**: PyTorch ResNet18
- **Data Layer**: SQLAlchemy ORM

### Database
- **Development**: SQLite
- **Production**: PostgreSQL (recommended)

### AI Model
- **Architecture**: ResNet18
- **Framework**: PyTorch
- **Input**: ECG images (224x224)
- **Output**: 6 cardiac conditions

## Use Cases by Actor

### Patient (10 use cases)
1. Register Account
2. Login
3. Upload ECG Image
4. View AI Analysis
5. View ECG History
6. Download Report
7. Submit Complaint
8. Submit Feedback
9. View Prescriptions
10. Update Profile

### Doctor (8 use cases)
1. Register as Doctor
2. Login
3. View Pending ECG Reviews
4. Review ECG Analysis
5. Add Diagnosis
6. Create Prescription
7. View Assigned Patients
8. View Dashboard Stats

### Admin (6 use cases)
1. Approve Doctor Registration
2. Manage Users
3. View System Statistics
4. Handle Complaints
5. Moderate Feedback
6. View All ECG Records

### AI System (4 use cases)
1. Analyze ECG Image
2. Generate Predictions
3. Assess Severity
4. Generate Recommendations

## Class Hierarchy

```
User (Base Class)
├── Patient
├── Doctor
└── Admin

Services
├── ECGPredictor (AI)
├── MLService (Business Logic)
├── PDFService (Report Generation)
└── AuthService (Authentication)

Controllers
├── ECGController
├── DoctorController
├── PatientController
└── AdminController
```

## API Endpoints by Controller

### ECGController
- `POST /api/ecg/upload`
- `POST /api/ecg/analyze/{id}`
- `GET /api/ecg/records`
- `POST /api/ecg/records/{id}/generate-report`
- `GET /api/ecg/reports/{id}/download`

### DoctorController
- `GET /api/doctor/dashboard/stats`
- `GET /api/doctor/ecg-records/pending`
- `PUT /api/doctor/ecg-records/{id}/review`
- `POST /api/doctor/prescriptions`

### PatientController
- `GET /api/patient/dashboard/stats`
- `GET /api/patient/ecg-records`
- `POST /api/patient/complaints`
- `POST /api/patient/feedback`

### AdminController
- `GET /api/admin/dashboard/stats`
- `GET /api/admin/doctors/pending`
- `PUT /api/admin/doctors/{id}/approve`
- `GET /api/admin/users`

## Workflow Summaries

### Patient ECG Analysis Workflow
1. Patient uploads ECG image
2. System creates ECG record
3. AI analyzes image (< 2 seconds)
4. System stores prediction and confidence
5. Patient views results
6. Patient generates PDF report
7. Patient downloads report

### Doctor Review Workflow
1. Doctor logs in
2. Views pending ECG reviews (sorted by priority)
3. Selects ECG to review
4. Views AI analysis
5. Adds diagnosis and comments
6. Creates prescription (if needed)
7. Marks ECG as reviewed
8. Generates final report

### Admin Approval Workflow
1. Doctor registers
2. Admin receives notification
3. Admin reviews doctor credentials
4. Admin approves or rejects
5. Doctor receives notification
6. Doctor can access system (if approved)

---

**For Full Diagrams**: See `uml_diagrams.md`
**For Implementation Details**: See `complete_integration_walkthrough.md`
**For Testing Guide**: See `frontend/SETUP_AND_TESTING.md`
