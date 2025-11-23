# Methodology and Development Approach

## 1. Software Development Model

### 1.1 Agile Development Methodology

The Heart Disease Prediction System follows an **Agile Iterative Development Model** with the following characteristics:

#### **Agile Framework: Scrum**
- **Sprint Duration**: 2-week sprints
- **Sprint Planning**: Requirements gathering and task breakdown
- **Daily Standups**: Progress tracking and blocker identification
- **Sprint Review**: Demonstration of completed features
- **Sprint Retrospective**: Continuous improvement discussions

#### **Key Agile Practices Implemented**:

1. **Iterative Development**
   - Feature development in small, manageable increments
   - Continuous integration and testing
   - Regular feedback loops with stakeholders

2. **User Story Driven Development**
   - User stories for Patient, Doctor, and Admin roles
   - Acceptance criteria for each feature
   - Priority-based backlog management

3. **Continuous Integration/Continuous Deployment (CI/CD)**
   - Automated testing for backend APIs
   - Version control using Git
   - Automated deployment pipelines

4. **Test-Driven Development (TDD)**
   - Unit tests for critical business logic
   - Integration tests for API endpoints
   - End-to-end testing for user workflows

#### **Development Phases**:

```mermaid
graph LR
    A[Requirements Analysis] --> B[Design & Architecture]
    B --> C[Sprint Planning]
    C --> D[Development Sprint 1-2 weeks]
    D --> E[Testing & QA]
    E --> F[Sprint Review]
    F --> G{More Features?}
    G -->|Yes| C
    G -->|No| H[Deployment]
    H --> I[Maintenance & Support]
```

**Phase 1: Requirements Analysis** (Week 1-2)
- Stakeholder interviews
- User story creation
- Feature prioritization
- Technical feasibility study

**Phase 2: Design & Architecture** (Week 3-4)
- System architecture design
- Database schema design
- API endpoint design
- UI/UX wireframing

**Phase 3: Development Sprints** (Week 5-16)
- Sprint 1-2: User authentication and authorization
- Sprint 3-4: ECG upload and AI analysis
- Sprint 5-6: Doctor review workflow
- Sprint 7-8: Admin dashboard and user management
- Sprint 9-10: Report generation and notifications
- Sprint 11-12: Testing, bug fixes, and optimization

**Phase 4: Testing & Quality Assurance** (Week 17-18)
- Unit testing (90%+ coverage)
- Integration testing
- User acceptance testing (UAT)
- Performance testing
- Security testing

**Phase 5: Deployment** (Week 19-20)
- Staging environment deployment
- Production deployment
- User training
- Documentation

**Phase 6: Maintenance & Support** (Ongoing)
- Bug fixes
- Feature enhancements
- Performance monitoring
- User support

---

## 2. Technology Stack

### 2.1 Frontend Technologies

#### **Mobile Application Framework**
- **Flutter 3.7.2+**
  - Cross-platform mobile development (Android & iOS)
  - Single codebase for multiple platforms
  - Native performance
  - Rich UI components (Material Design & Cupertino)
  - Hot reload for rapid development

#### **State Management**
- **GetX 4.7.2**
  - Reactive state management
  - Dependency injection
  - Route management
  - Lightweight and performant

#### **Key Flutter Packages**
| Package | Version | Purpose |
|---------|---------|---------|
| `http` | 1.4.0 | REST API communication |
| `image_picker` | 1.0.7 | Camera and gallery access |
| `file_picker` | 10.2.0 | File selection |
| `shared_preferences` | 2.5.3 | Local data persistence |
| `sqflite` | 2.3.2 | Local SQLite database |
| `connectivity_plus` | 6.1.4 | Network connectivity check |
| `firebase_core` | Latest | Firebase integration |
| `firebase_analytics` | Latest | Analytics tracking |
| `firebase_crashlytics` | Latest | Crash reporting |
| `path_provider` | 2.1.5 | File system access |
| `permission_handler` | 12.0.1 | Runtime permissions |

#### **UI/UX Libraries**
- `font_awesome_flutter`: Icon library
- `flutter_spinkit`: Loading indicators
- `fl_chart`: Data visualization
- `cached_network_image`: Image caching

---

### 2.2 Backend Technologies

#### **Web Framework**
- **FastAPI 0.115.14**
  - Modern, fast Python web framework
  - Automatic API documentation (Swagger/OpenAPI)
  - Type hints and validation
  - Asynchronous request handling
  - High performance (comparable to Node.js)

#### **ASGI Server**
- **Uvicorn 0.35.0**
  - Lightning-fast ASGI server
  - Production-ready
  - WebSocket support
  - Auto-reload in development

#### **Database**
- **SQLAlchemy 2.0.41** (ORM)
  - Object-Relational Mapping
  - Database abstraction
  - Migration support via Alembic
  
- **SQLite** (Development)
  - Lightweight, file-based database
  - Zero configuration
  
- **PostgreSQL** (Production - Recommended)
  - Robust, scalable RDBMS
  - ACID compliance
  - Advanced features (JSON support, full-text search)

#### **Authentication & Security**
| Technology | Purpose |
|------------|---------|
| `python-jose` 3.5.0 | JWT token generation and validation |
| `passlib` 1.7.4 | Password hashing (bcrypt) |
| `bcrypt` 4.3.0 | Secure password hashing algorithm |
| `cryptography` 45.0.5 | Encryption utilities |
| `python-dotenv` 1.1.1 | Environment variable management |

#### **Data Validation**
- **Pydantic 2.11.7**
  - Data validation using Python type hints
  - JSON schema generation
  - Settings management

---

### 2.3 Artificial Intelligence & Machine Learning

#### **Deep Learning Framework**
- **PyTorch 2.0+**
  - Industry-standard deep learning framework
  - Dynamic computational graphs
  - GPU acceleration support
  - Production deployment capabilities

- **TorchVision**
  - Pre-trained models
  - Image transformations
  - Computer vision utilities

#### **AI Model Architecture**
- **ResNet18 (Residual Neural Network)**
  - 18-layer deep convolutional neural network
  - Pre-trained on ImageNet
  - Fine-tuned for ECG image classification
  - Input: 224x224 RGB images
  - Output: 6 cardiac condition classes

#### **Model Specifications**
| Specification | Value |
|---------------|-------|
| Architecture | ResNet18 |
| Input Size | 224 × 224 × 3 (RGB) |
| Number of Classes | 6 |
| Model Size | ~45 MB |
| Inference Time | < 1 second |
| Framework | PyTorch |
| Accuracy | Based on training dataset |

#### **Supported Cardiac Conditions**
1. **Normal (N)** - Normal sinus rhythm
2. **Myocardial Infarction (M)** - Heart attack
3. **Ventricular Ectopic (V)** - Premature ventricular contractions
4. **Supraventricular Ectopic (S)** - Premature atrial contractions
5. **Fusion Beat (F)** - Mixed cardiac activity
6. **Unclassifiable (Q)** - Requires expert review

#### **Image Processing**
- **OpenCV** - Image preprocessing
- **Pillow** - Image manipulation
- **NumPy 1.26.4** - Numerical computations

---

### 2.4 Report Generation

#### **PDF Generation**
- **ReportLab 3.6.13**
  - Professional PDF document creation
  - Custom layouts and styling
  - Image embedding
  - Table generation
  - Medical report templates

---

### 2.5 Development Tools

#### **Version Control**
- **Git** - Distributed version control
- **GitHub/GitLab** - Code repository and collaboration

#### **IDE & Editors**
- **Visual Studio Code** - Primary development IDE
- **Android Studio** - Android development and testing
- **Xcode** - iOS development (macOS only)

#### **Testing Tools**
- **pytest** - Python unit testing
- **Flutter Test** - Flutter widget and integration testing
- **Postman** - API testing

#### **Monitoring & Analytics**
- **Firebase Analytics** - User behavior tracking
- **Firebase Crashlytics** - Crash reporting
- **Custom logging** - Application logs

---

## 3. System Architecture

### 3.1 Architectural Pattern

The system follows a **Three-Tier Architecture** with **Microservices-inspired** design:

```mermaid
graph TB
    subgraph "Presentation Layer"
        A[Flutter Mobile App]
        B[Web Interface Optional]
    end
    
    subgraph "Application Layer"
        C[FastAPI Backend]
        D[Authentication Service]
        E[ECG Analysis Service]
        F[Report Generation Service]
        G[Notification Service]
    end
    
    subgraph "Data Layer"
        H[(Database<br/>SQLite/PostgreSQL)]
        I[File Storage<br/>ECG Images & Reports]
        J[AI Model Storage]
    end
    
    subgraph "External Services"
        K[Firebase Analytics]
        L[Firebase Crashlytics]
        M[Email Service]
    end
    
    A --> C
    B --> C
    C --> D
    C --> E
    C --> F
    C --> G
    
    D --> H
    E --> H
    E --> J
    F --> H
    F --> I
    G --> M
    
    A --> K
    A --> L
```

### 3.2 Architectural Layers

#### **Layer 1: Presentation Layer (Frontend)**

**Responsibilities**:
- User interface rendering
- User input handling
- State management
- API communication
- Local data caching

**Components**:
- **UI Widgets**: Reusable Flutter widgets
- **Controllers**: GetX controllers for state management
- **Services**: API service, session service, storage service
- **Models**: Data models matching backend schemas

**Design Pattern**: **Model-View-Controller (MVC)** with **Repository Pattern**

```
frontend/
├── lib/
│   ├── core/
│   │   ├── services/      # API, Auth, Storage services
│   │   ├── models/        # Data models
│   │   ├── bindings/      # Dependency injection
│   │   └── themes/        # UI themes
│   ├── features/
│   │   ├── auth/          # Authentication screens
│   │   ├── patient/       # Patient dashboard
│   │   ├── doctor/        # Doctor dashboard
│   │   ├── admin/         # Admin dashboard
│   │   └── ecg/           # ECG analysis screens
│   └── main.dart          # Application entry point
```

---

#### **Layer 2: Application Layer (Backend)**

**Responsibilities**:
- Business logic implementation
- API endpoint management
- Authentication and authorization
- Data validation
- AI model inference
- Report generation

**Components**:

1. **API Routes** (Controllers)
   - `auth.py` - Authentication endpoints
   - `patient.py` - Patient operations
   - `doctor.py` - Doctor operations
   - `admin.py` - Admin operations
   - `ecg.py` - ECG analysis endpoints

2. **Services** (Business Logic)
   - `auth_service.py` - Authentication logic
   - `ml_service.py` - AI model management
   - `pdf_service.py` - Report generation
   - `session_service.py` - Session management

3. **AI Models**
   - `ecg_predictor.py` - ECG prediction service
   - `resnet18_ecg_finetuned_simple.pth` - Trained model

4. **Middleware**
   - CORS middleware
   - Rate limiting
   - Audit logging
   - Error handling

**Design Pattern**: **Layered Architecture** with **Service-Oriented Architecture (SOA)**

```
backend/
├── app/
│   ├── routes/            # API endpoints
│   ├── services/          # Business logic
│   ├── models/            # Database models
│   ├── schemas/           # Pydantic schemas
│   ├── core/              # Configuration & dependencies
│   └── main.py            # Application entry point
├── ai_models/
│   └── ecg_predictor.py   # AI inference service
└── requirements.txt       # Python dependencies
```

---

#### **Layer 3: Data Layer**

**Responsibilities**:
- Data persistence
- Data retrieval
- File storage
- Model storage

**Components**:

1. **Relational Database**
   - **Tables**: users, ecg_records, prescriptions, complaints, feedback
   - **ORM**: SQLAlchemy
   - **Migrations**: Alembic

2. **File Storage**
   - ECG images (JPG, PNG, PDF)
   - Generated reports (PDF)
   - Doctor credentials

3. **Model Storage**
   - Pre-trained AI models
   - Model checkpoints

---

### 3.3 Communication Architecture

#### **Client-Server Communication**

**Protocol**: **HTTP/HTTPS** with **RESTful API**

**API Design Principles**:
- Resource-based URLs
- Standard HTTP methods (GET, POST, PUT, DELETE)
- JSON request/response format
- Stateless communication
- JWT-based authentication

**Example API Endpoints**:
```
POST   /api/auth/login              # User login
POST   /api/auth/register           # User registration
GET    /api/auth/me                 # Get current user
POST   /api/ecg/upload              # Upload ECG image
POST   /api/ecg/analyze/{id}        # Analyze ECG
GET    /api/ecg/records             # List ECG records
POST   /api/ecg/records/{id}/generate-report  # Generate PDF
GET    /api/doctor/ecg-records/pending        # Pending reviews
PUT    /api/doctor/ecg-records/{id}/review    # Add review
POST   /api/doctor/prescriptions    # Create prescription
GET    /api/admin/dashboard/stats   # Admin statistics
```

#### **Authentication Flow**

```mermaid
sequenceDiagram
    participant Client
    participant API
    participant AuthService
    participant Database
    
    Client->>API: POST /api/auth/login
    API->>AuthService: Validate credentials
    AuthService->>Database: Query user
    Database-->>AuthService: User data
    AuthService->>AuthService: Verify password
    AuthService->>AuthService: Generate JWT token
    AuthService-->>API: Access token + Refresh token
    API-->>Client: 200 OK + Tokens
    
    Note over Client: Store tokens locally
    
    Client->>API: GET /api/ecg/records<br/>Authorization: Bearer {token}
    API->>AuthService: Verify token
    AuthService-->>API: User authenticated
    API-->>Client: ECG records
```

---

### 3.4 Data Flow Architecture

#### **ECG Analysis Workflow**

```mermaid
graph LR
    A[Patient] -->|1. Upload ECG| B[Flutter App]
    B -->|2. HTTP POST| C[FastAPI Backend]
    C -->|3. Save File| D[File Storage]
    C -->|4. Create Record| E[(Database)]
    C -->|5. Trigger Analysis| F[ML Service]
    F -->|6. Load Image| D
    F -->|7. Preprocess| G[Image Processing]
    G -->|8. Inference| H[ResNet18 Model]
    H -->|9. Predictions| F
    F -->|10. Assess Severity| F
    F -->|11. Generate Recommendations| F
    F -->|12. Return Results| C
    C -->|13. Update Record| E
    C -->|14. Send Response| B
    B -->|15. Display Results| A
```

#### **Doctor Review Workflow**

```mermaid
graph LR
    A[Doctor] -->|1. View Queue| B[Flutter App]
    B -->|2. GET Pending| C[FastAPI Backend]
    C -->|3. Query| D[(Database)]
    D -->|4. Pending ECGs| C
    C -->|5. Response| B
    B -->|6. Display Queue| A
    A -->|7. Select ECG| B
    B -->|8. Add Review| C
    C -->|9. Update Record| D
    C -->|10. Create Prescription| D
    C -->|11. Generate Report| E[PDF Service]
    E -->|12. Save PDF| F[File Storage]
    C -->|13. Notify Patient| G[Notification Service]
```

---

### 3.5 Security Architecture

#### **Security Layers**

1. **Authentication**
   - JWT (JSON Web Tokens)
   - Access tokens (30 min expiry)
   - Refresh tokens (7 days expiry)
   - Password hashing (bcrypt)

2. **Authorization**
   - Role-based access control (RBAC)
   - User types: Patient, Doctor, Admin
   - Endpoint-level permissions

3. **Data Security**
   - HTTPS/TLS encryption in transit
   - Password hashing at rest
   - SQL injection prevention (ORM)
   - Input validation (Pydantic)

4. **API Security**
   - CORS configuration
   - Rate limiting
   - Request size limits
   - File type validation

---

### 3.6 Scalability Architecture

#### **Horizontal Scalability**

**Current Architecture**: Monolithic with modular design

**Future Scalability Options**:

1. **Load Balancing**
   - Multiple FastAPI instances
   - Nginx/HAProxy load balancer
   - Session persistence

2. **Database Scaling**
   - Read replicas
   - Connection pooling
   - Database sharding (if needed)

3. **Caching Layer**
   - Redis for session storage
   - API response caching
   - Model prediction caching

4. **Microservices Migration** (Future)
   - Auth Service
   - ECG Analysis Service
   - Report Generation Service
   - Notification Service

#### **Performance Optimization**

- **Backend**: Async/await for I/O operations
- **Frontend**: Lazy loading, image caching
- **AI**: Model optimization, batch processing
- **Database**: Indexing, query optimization

---

## 4. Development Environment Setup

### 4.1 Backend Setup

```bash
# Python 3.10+
python -m venv venv
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac

# Install dependencies
pip install -r requirements.txt

# Run development server
uvicorn app.main:app --reload
```

### 4.2 Frontend Setup

```bash
# Flutter 3.7.2+
flutter pub get

# Run on Android emulator
flutter run

# Run on iOS simulator
flutter run -d ios

# Run on web
flutter run -d chrome
```

---

## 5. Deployment Architecture

### 5.1 Development Environment
- Local development servers
- SQLite database
- Hot reload enabled
- Debug logging

### 5.2 Staging Environment
- Cloud-hosted backend (AWS/GCP/Azure)
- PostgreSQL database
- HTTPS enabled
- Performance monitoring

### 5.3 Production Environment
- Auto-scaling infrastructure
- Load balancer
- CDN for static assets
- Database backups
- Monitoring and alerting
- CI/CD pipeline

---

## 6. Quality Assurance Strategy

### 6.1 Testing Levels

1. **Unit Testing**
   - Backend: pytest (90%+ coverage)
   - Frontend: Flutter test

2. **Integration Testing**
   - API endpoint testing
   - Database integration testing

3. **System Testing**
   - End-to-end workflow testing
   - Performance testing
   - Security testing

4. **User Acceptance Testing (UAT)**
   - Beta testing with real users
   - Feedback collection
   - Bug reporting

### 6.2 Code Quality

- **Linting**: pylint, flake8 (Python), dartanalyzer (Flutter)
- **Code Review**: Peer review process
- **Documentation**: Inline comments, API documentation
- **Version Control**: Git branching strategy (GitFlow)

---

## 7. Maintenance and Support

### 7.1 Monitoring
- Application performance monitoring (APM)
- Error tracking (Firebase Crashlytics)
- User analytics (Firebase Analytics)
- Server health monitoring

### 7.2 Backup Strategy
- Daily database backups
- File storage backups
- Model versioning

### 7.3 Update Strategy
- Regular security patches
- Feature updates (monthly)
- Bug fixes (as needed)
- AI model retraining (quarterly)

---

## Summary

The Heart Disease Prediction System employs a modern, scalable architecture built on industry-standard technologies. The **Agile development methodology** ensures rapid iteration and continuous improvement, while the **three-tier architecture** provides clear separation of concerns. The **technology stack** combines Flutter for cross-platform mobile development, FastAPI for high-performance backend services, and PyTorch for state-of-the-art AI inference. This comprehensive approach ensures a robust, maintainable, and scalable healthcare solution.
