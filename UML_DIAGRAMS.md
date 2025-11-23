# Heart Disease Prediction App - UML Diagrams

## 1. Use Case Diagram

```mermaid
graph TB
    subgraph "Heart Disease Prediction System"
        subgraph "Patient Use Cases"
            UC1[Register Account]
            UC2[Login]
            UC3[Upload ECG Image]
            UC4[View AI Analysis]
            UC5[View ECG History]
            UC6[Download Report]
            UC7[Submit Complaint]
            UC8[Submit Feedback]
            UC9[View Prescriptions]
            UC10[Update Profile]
        end
        
        subgraph "Doctor Use Cases"
            UC11[Register as Doctor]
            UC12[View Pending ECG Reviews]
            UC13[Review ECG Analysis]
            UC14[Add Diagnosis]
            UC15[Create Prescription]
            UC16[View Assigned Patients]
            UC17[View Dashboard Stats]
            UC18[Generate Final Report]
        end
        
        subgraph "Admin Use Cases"
            UC19[Approve Doctor Registration]
            UC20[Manage Users]
            UC21[View System Statistics]
            UC22[Handle Complaints]
            UC23[Moderate Feedback]
            UC24[View All ECG Records]
        end
        
        subgraph "AI System Use Cases"
            UC25[Analyze ECG Image]
            UC26[Generate Predictions]
            UC27[Assess Severity]
            UC28[Generate Recommendations]
        end
    end
    
    Patient((Patient))
    Doctor((Doctor))
    Admin((Admin))
    AISystem((AI System))
    
    Patient --> UC1
    Patient --> UC2
    Patient --> UC3
    Patient --> UC4
    Patient --> UC5
    Patient --> UC6
    Patient --> UC7
    Patient --> UC8
    Patient --> UC9
    Patient --> UC10
    
    Doctor --> UC11
    Doctor --> UC2
    Doctor --> UC12
    Doctor --> UC13
    Doctor --> UC14
    Doctor --> UC15
    Doctor --> UC16
    Doctor --> UC17
    Doctor --> UC18
    
    Admin --> UC2
    Admin --> UC19
    Admin --> UC20
    Admin --> UC21
    Admin --> UC22
    Admin --> UC23
    Admin --> UC24
    
    UC3 -.includes.-> UC25
    UC25 -.includes.-> UC26
    UC26 -.includes.-> UC27
    UC27 -.includes.-> UC28
    
    UC13 -.extends.-> UC14
    UC14 -.extends.-> UC15
    UC15 -.extends.-> UC18
    
    UC19 -.extends.-> UC20
```

## 2. UML Class Diagram

```mermaid
classDiagram
    %% Core Models
    class User {
        +int id
        +string email
        +string password_hash
        +string full_name
        +string user_type
        +string phone
        +int age
        +string gender
        +bool is_active
        +bool is_approved
        +bool is_verified
        +datetime created_at
        +datetime updated_at
        +verify_password(password) bool
        +update_rating(rating) void
    }
    
    class Patient {
        +string blood_type
        +string medical_history
        +string emergency_contact
        +string allergies
        +get_ecg_records() List~ECGRecord~
        +get_prescriptions() List~Prescription~
    }
    
    class Doctor {
        +string specialization
        +string license_number
        +int years_experience
        +string education
        +float rating
        +float consultation_fee
        +string credentials_path
        +get_pending_reviews() List~ECGRecord~
        +get_assigned_patients() List~Patient~
    }
    
    class Admin {
        +string admin_level
        +get_pending_doctors() List~Doctor~
        +approve_doctor(doctor_id) bool
    }
    
    class ECGRecord {
        +int id
        +int patient_id
        +string original_filename
        +string file_path
        +int file_size
        +string ai_prediction
        +float confidence_score
        +json analysis_details
        +float processing_time
        +bool is_reviewed
        +int reviewed_by_id
        +datetime review_timestamp
        +string doctor_diagnosis
        +string doctor_comments
        +string doctor_recommendations
        +string priority_level
        +bool requires_immediate_attention
        +string report_status
        +string report_path
        +datetime created_at
        +mark_as_reviewed(doctor_id, diagnosis, comments) void
        +is_abnormal() bool
    }
    
    class Prescription {
        +int id
        +int patient_id
        +int doctor_id
        +int ecg_record_id
        +string diagnosis
        +json medications
        +string instructions
        +string lifestyle_recommendations
        +date follow_up_date
        +string status
        +datetime created_at
        +add_medication(medication) void
        +update_status(status) void
    }
    
    class Complaint {
        +int id
        +int complainant_id
        +int complained_about_id
        +string category
        +string subject
        +string description
        +string status
        +string admin_response
        +int resolved_by_id
        +datetime resolved_at
        +datetime created_at
        +resolve_complaint(admin_id, response) void
    }
    
    class Feedback {
        +int id
        +int reviewer_id
        +int reviewee_id
        +string feedback_type
        +int rating
        +string comment
        +bool is_approved
        +int moderated_by_id
        +string moderation_notes
        +datetime created_at
        +moderate_feedback(admin_id, approved, notes) void
    }
    
    %% Services
    class ECGPredictor {
        -model ResNet18
        -device string
        -class_names List~string~
        +load_model() void
        +predict(image) dict
        +preprocess_image(image) Tensor
        +get_recommendations(prediction) List~string~
        +assess_severity(prediction) string
    }
    
    class MLService {
        -predictor ECGPredictor
        +analyze_ecg(file_path) dict
        +system_status() dict
        -generate_detailed_analysis(prediction) dict
        -generate_recommendations(prediction) List~string~
    }
    
    class PDFService {
        +generate_ecg_report(ecg_record, options) string
        +generate_prescription_report(prescription) string
        -add_header(story, ecg_record) void
        -add_patient_info(story, ecg_record) void
        -add_ai_analysis(story, ecg_record) void
        -add_doctor_review(story, ecg_record) void
    }
    
    class AuthService {
        +register(user_data) User
        +login(email, password) dict
        +verify_token(token) User
        +refresh_token(refresh_token) dict
        +change_password(user, old_password, new_password) bool
    }
    
    %% Controllers/Routes
    class ECGController {
        +upload_ecg(file, user) ECGRecord
        +analyze_ecg(record_id, user) dict
        +get_ecg_records(user) List~ECGRecord~
        +generate_report(record_id, options) string
        +download_report(record_id, user) File
    }
    
    class DoctorController {
        +get_pending_reviews(doctor) List~ECGRecord~
        +review_ecg(record_id, review_data, doctor) ECGRecord
        +create_prescription(prescription_data, doctor) Prescription
        +get_dashboard_stats(doctor) dict
    }
    
    class PatientController {
        +get_dashboard_stats(patient) dict
        +get_ecg_records(patient) List~ECGRecord~
        +submit_complaint(complaint_data, patient) Complaint
        +submit_feedback(feedback_data, patient) Feedback
    }
    
    class AdminController {
        +approve_doctor(doctor_id, admin) bool
        +get_pending_doctors(admin) List~Doctor~
        +manage_user(user_id, action, admin) bool
        +get_dashboard_stats(admin) dict
    }
    
    %% Relationships
    User <|-- Patient : extends
    User <|-- Doctor : extends
    User <|-- Admin : extends
    
    Patient "1" --> "*" ECGRecord : uploads
    Doctor "1" --> "*" ECGRecord : reviews
    Patient "1" --> "*" Prescription : receives
    Doctor "1" --> "*" Prescription : creates
    ECGRecord "1" --> "0..1" Prescription : has
    
    Patient "1" --> "*" Complaint : submits
    User "0..1" --> "*" Complaint : complained_about
    Admin "0..1" --> "*" Complaint : resolves
    
    Patient "1" --> "*" Feedback : gives
    Doctor "1" --> "*" Feedback : receives
    Admin "0..1" --> "*" Feedback : moderates
    
    ECGController --> MLService : uses
    ECGController --> PDFService : uses
    ECGController --> ECGRecord : manages
    
    MLService --> ECGPredictor : uses
    
    DoctorController --> ECGRecord : manages
    DoctorController --> Prescription : creates
    
    PatientController --> ECGRecord : views
    PatientController --> Complaint : creates
    PatientController --> Feedback : creates
    
    AdminController --> User : manages
    AdminController --> Complaint : handles
    AdminController --> Feedback : moderates
```

## 3. Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ ECG_RECORDS : "uploads (patient)"
    USERS ||--o{ ECG_RECORDS : "reviews (doctor)"
    USERS ||--o{ PRESCRIPTIONS : "receives (patient)"
    USERS ||--o{ PRESCRIPTIONS : "creates (doctor)"
    USERS ||--o{ COMPLAINTS : "submits"
    USERS ||--o{ COMPLAINTS : "complained_about"
    USERS ||--o{ COMPLAINTS : "resolves (admin)"
    USERS ||--o{ FEEDBACK : "gives (reviewer)"
    USERS ||--o{ FEEDBACK : "receives (reviewee)"
    USERS ||--o{ FEEDBACK : "moderates (admin)"
    ECG_RECORDS ||--o| PRESCRIPTIONS : "has"
    
    USERS {
        int id PK
        string email UK
        string password_hash
        string full_name
        string user_type "patient|doctor|admin"
        string phone
        int age
        string gender
        string blood_type
        string medical_history
        string emergency_contact
        string specialization
        string license_number
        int years_experience
        string education
        float rating
        float consultation_fee
        bool is_active
        bool is_approved
        bool is_verified
        datetime created_at
        datetime updated_at
    }
    
    ECG_RECORDS {
        int id PK
        int patient_id FK
        string original_filename
        string file_path
        int file_size
        string ai_prediction
        float confidence_score
        json analysis_details
        float processing_time
        bool is_reviewed
        int reviewed_by_id FK
        datetime review_timestamp
        string doctor_diagnosis
        string doctor_comments
        string doctor_recommendations
        string priority_level "normal|high|urgent"
        bool requires_immediate_attention
        string report_status "pending|completed"
        string report_path
        string symptoms
        string patient_notes
        datetime created_at
        datetime updated_at
    }
    
    PRESCRIPTIONS {
        int id PK
        int patient_id FK
        int doctor_id FK
        int ecg_record_id FK
        string diagnosis
        json medications
        string instructions
        string lifestyle_recommendations
        date follow_up_date
        string status "active|completed|cancelled"
        datetime created_at
        datetime updated_at
    }
    
    COMPLAINTS {
        int id PK
        int complainant_id FK
        int complained_about_id FK
        string category
        string subject
        string description
        string status "open|in_progress|resolved|closed"
        string admin_response
        int resolved_by_id FK
        datetime resolved_at
        datetime created_at
        datetime updated_at
    }
    
    FEEDBACK {
        int id PK
        int reviewer_id FK
        int reviewee_id FK
        string feedback_type "doctor|system|general"
        int rating "1-5"
        string comment
        bool is_approved
        int moderated_by_id FK
        string moderation_notes
        datetime created_at
        datetime updated_at
    }
```

## 4. Sequence Diagram - Patient ECG Upload & Analysis

```mermaid
sequenceDiagram
    actor Patient
    participant Frontend
    participant AuthService
    participant ECGController
    participant MLService
    participant ECGPredictor
    participant Database
    participant PDFService
    
    Patient->>Frontend: Upload ECG Image
    Frontend->>AuthService: Verify Token
    AuthService-->>Frontend: Token Valid
    
    Frontend->>ECGController: POST /api/ecg/upload
    ECGController->>Database: Create ECG Record
    Database-->>ECGController: Record Created (ID: 123)
    ECGController-->>Frontend: Upload Success
    
    Frontend->>ECGController: POST /api/ecg/analyze/123
    ECGController->>Database: Get ECG Record
    Database-->>ECGController: ECG Record Data
    
    ECGController->>MLService: analyze_ecg(file_path)
    MLService->>ECGPredictor: predict(image)
    
    ECGPredictor->>ECGPredictor: Load & Preprocess Image
    ECGPredictor->>ECGPredictor: Run ResNet18 Model
    ECGPredictor->>ECGPredictor: Assess Severity
    ECGPredictor->>ECGPredictor: Generate Recommendations
    
    ECGPredictor-->>MLService: Prediction Results
    MLService-->>ECGController: Analysis Complete
    
    ECGController->>Database: Update ECG Record
    Database-->>ECGController: Updated
    
    ECGController-->>Frontend: Analysis Results
    Frontend-->>Patient: Display Results
    
    Patient->>Frontend: Generate Report
    Frontend->>ECGController: POST /api/ecg/records/123/generate-report
    ECGController->>PDFService: generate_ecg_report(ecg_record)
    PDFService->>PDFService: Create PDF
    PDFService-->>ECGController: Report Path
    
    ECGController->>Database: Update Report Path
    ECGController-->>Frontend: Report Generated
    Frontend-->>Patient: Download Report
```

## 5. Sequence Diagram - Doctor Review Workflow

```mermaid
sequenceDiagram
    actor Doctor
    participant Frontend
    participant AuthService
    participant DoctorController
    participant Database
    participant PDFService
    
    Doctor->>Frontend: Login
    Frontend->>AuthService: Authenticate
    AuthService-->>Frontend: Token + User Data
    
    Doctor->>Frontend: View Pending Reviews
    Frontend->>DoctorController: GET /api/doctor/ecg-records/pending
    DoctorController->>Database: Query Pending ECGs
    Database-->>DoctorController: List of Pending ECGs
    DoctorController-->>Frontend: Pending Reviews (sorted by priority)
    Frontend-->>Doctor: Display Queue
    
    Doctor->>Frontend: Select ECG to Review
    Frontend->>DoctorController: GET /api/doctor/ecg-records/456
    DoctorController->>Database: Get ECG Details
    Database-->>DoctorController: ECG Record + AI Analysis
    DoctorController-->>Frontend: ECG Details
    Frontend-->>Doctor: Display AI Analysis
    
    Doctor->>Frontend: Add Diagnosis & Comments
    Frontend->>DoctorController: PUT /api/doctor/ecg-records/456/review
    DoctorController->>Database: Update ECG Record
    Database-->>DoctorController: Updated
    DoctorController-->>Frontend: Review Saved
    
    Doctor->>Frontend: Create Prescription
    Frontend->>DoctorController: POST /api/doctor/prescriptions
    DoctorController->>Database: Create Prescription
    Database-->>DoctorController: Prescription Created
    DoctorController-->>Frontend: Prescription Saved
    
    Doctor->>Frontend: Generate Final Report
    Frontend->>DoctorController: POST /api/ecg/records/456/generate-report
    DoctorController->>PDFService: generate_ecg_report(ecg_record)
    PDFService->>PDFService: Create PDF with AI + Doctor Review
    PDFService-->>DoctorController: Report Path
    DoctorController->>Database: Update Report Status
    DoctorController-->>Frontend: Report Ready
    Frontend-->>Doctor: Report Generated
```

## 6. Component Diagram

```mermaid
graph TB
    subgraph "Frontend - Flutter App"
        UI[User Interface]
        APIService[API Service]
        AuthService_F[Auth Service]
        StateManagement[GetX State Management]
    end
    
    subgraph "Backend - FastAPI"
        subgraph "API Layer"
            AuthRoutes[Auth Routes]
            ECGRoutes[ECG Routes]
            DoctorRoutes[Doctor Routes]
            PatientRoutes[Patient Routes]
            AdminRoutes[Admin Routes]
        end
        
        subgraph "Service Layer"
            AuthService_B[Auth Service]
            MLService_B[ML Service]
            PDFService_B[PDF Service]
            SessionService[Session Service]
        end
        
        subgraph "AI Layer"
            ECGPredictor_B[ECG Predictor]
            ResNet18[ResNet18 Model]
        end
        
        subgraph "Data Layer"
            Models[SQLAlchemy Models]
            Database[(SQLite/PostgreSQL)]
        end
    end
    
    subgraph "External Services"
        Firebase[Firebase Analytics]
        Storage[File Storage]
    end
    
    UI --> APIService
    APIService --> AuthService_F
    APIService --> StateManagement
    
    APIService --> AuthRoutes
    APIService --> ECGRoutes
    APIService --> DoctorRoutes
    APIService --> PatientRoutes
    APIService --> AdminRoutes
    
    AuthRoutes --> AuthService_B
    ECGRoutes --> MLService_B
    ECGRoutes --> PDFService_B
    DoctorRoutes --> MLService_B
    
    MLService_B --> ECGPredictor_B
    ECGPredictor_B --> ResNet18
    
    AuthRoutes --> Models
    ECGRoutes --> Models
    DoctorRoutes --> Models
    PatientRoutes --> Models
    AdminRoutes --> Models
    
    Models --> Database
    
    PDFService_B --> Storage
    ECGRoutes --> Storage
    
    UI --> Firebase
```

## 7. Deployment Diagram

```mermaid
graph TB
    subgraph "Client Devices"
        Android[Android Device]
        iOS[iOS Device]
        Web[Web Browser]
    end
    
    subgraph "Cloud Infrastructure"
        subgraph "Application Server"
            FastAPI[FastAPI Backend<br/>Port 8000]
            Uvicorn[Uvicorn ASGI Server]
        end
        
        subgraph "AI Services"
            PyTorch[PyTorch Runtime]
            Model[ResNet18 Model<br/>45MB]
        end
        
        subgraph "Data Storage"
            DB[(Database<br/>SQLite/PostgreSQL)]
            FileStorage[File Storage<br/>ECG Images & Reports]
        end
        
        subgraph "External Services"
            Firebase[Firebase<br/>Analytics & Auth]
        end
    end
    
    Android -->|HTTPS| FastAPI
    iOS -->|HTTPS| FastAPI
    Web -->|HTTPS| FastAPI
    
    FastAPI --> Uvicorn
    FastAPI --> PyTorch
    PyTorch --> Model
    
    FastAPI --> DB
    FastAPI --> FileStorage
    FastAPI --> Firebase
```

---

## Diagram Descriptions

### Use Case Diagram
Shows all interactions between actors (Patient, Doctor, Admin, AI System) and the system's use cases. Demonstrates the complete functionality available to each user role.

### UML Class Diagram
Illustrates the object-oriented structure of the application, including:
- Core models (User, Patient, Doctor, Admin, ECGRecord, Prescription, etc.)
- Service classes (ECGPredictor, MLService, PDFService, AuthService)
- Controller classes (ECGController, DoctorController, etc.)
- Relationships and inheritance hierarchies

### Entity Relationship Diagram (ERD)
Shows the database schema with:
- All tables and their attributes
- Primary keys (PK) and foreign keys (FK)
- Relationships and cardinalities
- Data types and constraints

### Sequence Diagrams
Demonstrate the flow of operations for:
- Patient ECG upload and AI analysis workflow
- Doctor review and prescription creation workflow

### Component Diagram
Shows the high-level architecture with:
- Frontend components (Flutter app)
- Backend layers (API, Service, AI, Data)
- External services integration

### Deployment Diagram
Illustrates the physical deployment architecture showing how components are distributed across devices and servers.

---

**Note**: These diagrams are rendered using Mermaid syntax and can be viewed in any Markdown viewer that supports Mermaid diagrams (GitHub, GitLab, VS Code with Mermaid extension, etc.).
