# Heart Disease Prediction App - Detailed Sequence & Activity Diagrams

**📋 Instructions**: 
1. Copy any diagram code below (between the ```mermaid markers)
2. Go to https://mermaid.live/
3. Paste the code
4. View and export as PNG/SVG

---

## 1. LOGIN - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant AuthController
    participant Database
    participant SessionService
    
    User->>Frontend: Enter Email & Password
    User->>Frontend: Click Login
    Frontend->>Frontend: Validate Input
    
    alt Invalid Input
        Frontend-->>User: Show Validation Error
    else Valid Input
        Frontend->>AuthController: POST /api/auth/login
        AuthController->>Database: Query User by Email
        
        alt User Not Found
            Database-->>AuthController: No User
            AuthController-->>Frontend: 404 User Not Found
            Frontend-->>User: Invalid Credentials
        else User Found
            Database-->>AuthController: User Data
            AuthController->>AuthController: Verify Password Hash
            
            alt Invalid Password
                AuthController-->>Frontend: 401 Unauthorized
                Frontend-->>User: Invalid Credentials
            else Valid Password
                AuthController->>SessionService: Create Session
                SessionService->>SessionService: Generate JWT Token
                SessionService-->>AuthController: Access Token + Refresh Token
                AuthController->>Database: Update Last Login
                AuthController-->>Frontend: 200 OK + Tokens + User Data
                Frontend->>Frontend: Store Tokens
                Frontend->>Frontend: Update State
                
                alt User Type = Patient
                    Frontend-->>User: Redirect to Patient Dashboard
                else User Type = Doctor
                    Frontend-->>User: Redirect to Doctor Dashboard
                else User Type = Admin
                    Frontend-->>User: Redirect to Admin Dashboard
                end
            end
        end
    end
```

---

## 2. LOGIN - Activity Diagram

```mermaid
flowchart TD
    Start([User Opens App]) --> EnterCreds[Enter Email & Password]
    EnterCreds --> ClickLogin[Click Login Button]
    ClickLogin --> ValidateInput{Input Valid?}
    
    ValidateInput -->|No| ShowError[Show Validation Error]
    ShowError --> EnterCreds
    
    ValidateInput -->|Yes| SendRequest[Send Login Request]
    SendRequest --> CheckUser{User Exists?}
    
    CheckUser -->|No| ShowInvalid[Show Invalid Credentials]
    ShowInvalid --> EnterCreds
    
    CheckUser -->|Yes| VerifyPassword{Password Correct?}
    
    VerifyPassword -->|No| ShowInvalid
    
    VerifyPassword -->|Yes| GenerateToken[Generate JWT Token]
    GenerateToken --> StoreToken[Store Token Locally]
    StoreToken --> CheckUserType{User Type?}
    
    CheckUserType -->|Patient| PatientDash[Navigate to Patient Dashboard]
    CheckUserType -->|Doctor| DoctorDash[Navigate to Doctor Dashboard]
    CheckUserType -->|Admin| AdminDash[Navigate to Admin Dashboard]
    
    PatientDash --> End([Login Complete])
    DoctorDash --> End
    AdminDash --> End
```

---

## 3. REGISTRATION - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant AuthController
    participant Database
    participant EmailService
    
    User->>Frontend: Select User Type (Patient/Doctor/Admin)
    User->>Frontend: Fill Registration Form
    User->>Frontend: Click Register
    
    Frontend->>Frontend: Validate Form Data
    
    alt Invalid Data
        Frontend-->>User: Show Validation Errors
    else Valid Data
        Frontend->>AuthController: POST /api/auth/register
        AuthController->>Database: Check Email Exists
        
        alt Email Already Exists
            Database-->>AuthController: Email Found
            AuthController-->>Frontend: 400 Email Already Registered
            Frontend-->>User: Email Already in Use
        else Email Available
            Database-->>AuthController: Email Available
            AuthController->>AuthController: Hash Password
            AuthController->>Database: Create User Record
            Database-->>AuthController: User Created
            
            alt User Type = Doctor
                AuthController->>Database: Set is_approved = False
                AuthController-->>Frontend: 201 Created (Pending Approval)
                Frontend-->>User: Registration Successful<br/>Awaiting Admin Approval
            else User Type = Patient
                AuthController->>Database: Set is_active = True
                AuthController->>EmailService: Send Welcome Email
                AuthController-->>Frontend: 201 Created
                Frontend-->>User: Registration Successful<br/>Please Login
            end
        end
    end
```

---

## 4. REGISTRATION - Activity Diagram

```mermaid
flowchart TD
    Start([User Clicks Register]) --> SelectType[Select User Type]
    SelectType --> FillForm[Fill Registration Form]
    FillForm --> Submit[Click Submit]
    Submit --> Validate{Form Valid?}
    
    Validate -->|No| ShowErrors[Show Validation Errors]
    ShowErrors --> FillForm
    
    Validate -->|Yes| CheckEmail{Email<br/>Already Exists?}
    
    CheckEmail -->|Yes| EmailError[Show Email Already Registered]
    EmailError --> FillForm
    
    CheckEmail -->|No| HashPassword[Hash Password]
    HashPassword --> CreateUser[Create User in Database]
    CreateUser --> CheckType{User Type?}
    
    CheckType -->|Patient| ActivatePatient[Set Active = True]
    ActivatePatient --> SendWelcome[Send Welcome Email]
    SendWelcome --> ShowSuccess1[Show Success Message]
    ShowSuccess1 --> RedirectLogin1[Redirect to Login]
    
    CheckType -->|Doctor| SetPending[Set Approved = False]
    SetPending --> NotifyAdmin[Notify Admin]
    NotifyAdmin --> ShowSuccess2[Show Pending Approval Message]
    ShowSuccess2 --> RedirectLogin2[Redirect to Login]
    
    RedirectLogin1 --> End([Registration Complete])
    RedirectLogin2 --> End
```

---

## 5. DISEASE PREDICTION (ECG Analysis) - Sequence Diagram

```mermaid
sequenceDiagram
    actor Patient
    participant Frontend
    participant ECGController
    participant MLService
    participant ECGPredictor
    participant ResNet18
    participant Database
    
    Patient->>Frontend: Click Upload ECG
    Patient->>Frontend: Select ECG Image
    Patient->>Frontend: Add Symptoms (Optional)
    Patient->>Frontend: Click Analyze
    
    Frontend->>Frontend: Validate File (Type, Size)
    Frontend->>ECGController: POST /api/ecg/upload
    ECGController->>Database: Create ECG Record
    Database-->>ECGController: Record ID: 123
    ECGController-->>Frontend: Upload Success
    
    Frontend->>ECGController: POST /api/ecg/analyze/123
    ECGController->>Database: Get ECG Record
    Database-->>ECGController: ECG Record Data
    
    ECGController->>MLService: analyze_ecg(file_path)
    MLService->>ECGPredictor: predict(image)
    
    ECGPredictor->>ECGPredictor: Load Image
    ECGPredictor->>ECGPredictor: Preprocess (Resize, Normalize)
    ECGPredictor->>ResNet18: Forward Pass
    ResNet18-->>ECGPredictor: Raw Predictions [6 classes]
    
    ECGPredictor->>ECGPredictor: Calculate Confidence
    ECGPredictor->>ECGPredictor: Assess Severity
    ECGPredictor->>ECGPredictor: Generate Recommendations
    ECGPredictor-->>MLService: Prediction Results
    
    MLService->>MLService: Format Analysis Details
    MLService-->>ECGController: Complete Analysis
    
    ECGController->>Database: Update ECG Record<br/>(Prediction, Confidence, Severity)
    Database-->>ECGController: Updated
    
    ECGController-->>Frontend: Analysis Results
    Frontend->>Frontend: Display Results
    Frontend-->>Patient: Show Prediction, Confidence,<br/>Severity, Recommendations
```

---

## 6. DISEASE PREDICTION - Activity Diagram

```mermaid
flowchart TD
    Start([Patient Opens ECG Upload]) --> SelectImage[Select ECG Image]
    SelectImage --> AddSymptoms[Add Symptoms Optional]
    AddSymptoms --> ClickAnalyze[Click Analyze]
    
    ClickAnalyze --> ValidateFile{File Valid?<br/>Type & Size}
    
    ValidateFile -->|No| FileError[Show File Error]
    FileError --> SelectImage
    
    ValidateFile -->|Yes| UploadFile[Upload to Server]
    UploadFile --> CreateRecord[Create ECG Record]
    CreateRecord --> LoadImage[Load ECG Image]
    LoadImage --> Preprocess[Preprocess Image<br/>224x224, Normalize]
    
    Preprocess --> RunModel[Run ResNet18 Model]
    RunModel --> GetPredictions[Get 6 Class Probabilities]
    GetPredictions --> CalcConfidence[Calculate Confidence Score]
    CalcConfidence --> AssessSeverity[Assess Severity Level]
    
    AssessSeverity --> CheckSeverity{Severity?}
    
    CheckSeverity -->|Normal| SetNormal[Priority: Normal]
    CheckSeverity -->|Mild/Moderate| SetMedium[Priority: Medium]
    CheckSeverity -->|Severe/Critical| SetUrgent[Priority: Urgent<br/>Flag for Doctor]
    
    SetNormal --> GenRecommendations[Generate Recommendations]
    SetMedium --> GenRecommendations
    SetUrgent --> GenRecommendations
    
    GenRecommendations --> SaveResults[Save to Database]
    SaveResults --> DisplayResults[Display Results to Patient]
    DisplayResults --> End([Analysis Complete])
```

---

## 7. GENERATE REPORT - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant ECGController
    participant PDFService
    participant Database
    participant FileStorage
    
    User->>Frontend: Click Generate Report
    Frontend->>ECGController: POST /api/ecg/records/123/generate-report
    
    ECGController->>Database: Get ECG Record
    Database-->>ECGController: ECG Record + Patient Data
    
    ECGController->>PDFService: generate_ecg_report(ecg_record, options)
    
    PDFService->>PDFService: Create PDF Document
    PDFService->>PDFService: Add Header (Report ID, Date)
    PDFService->>PDFService: Add Patient Information
    PDFService->>PDFService: Add AI Analysis Results
    
    alt ECG is Reviewed
        PDFService->>PDFService: Add Doctor Review Section
        PDFService->>PDFService: Add Diagnosis & Comments
    end
    
    PDFService->>PDFService: Add Recommendations
    PDFService->>PDFService: Add ECG Image
    PDFService->>PDFService: Add Disclaimer & Footer
    
    PDFService->>FileStorage: Save PDF File
    FileStorage-->>PDFService: File Path
    PDFService-->>ECGController: Report Generated
    
    ECGController->>Database: Update report_path & status
    Database-->>ECGController: Updated
    
    ECGController-->>Frontend: Report Ready + Download URL
    Frontend-->>User: Show Download Button
    
    User->>Frontend: Click Download
    Frontend->>ECGController: GET /api/ecg/reports/123/download
    ECGController->>FileStorage: Get PDF File
    FileStorage-->>ECGController: PDF File
    ECGController-->>Frontend: PDF File Stream
    Frontend-->>User: Download PDF
```

---

## 8. GENERATE REPORT - Activity Diagram

```mermaid
flowchart TD
    Start([User Clicks Generate Report]) --> CheckAuth{User<br/>Authenticated?}
    
    CheckAuth -->|No| ShowLogin[Redirect to Login]
    ShowLogin --> End1([End])
    
    CheckAuth -->|Yes| GetRecord[Fetch ECG Record from DB]
    GetRecord --> CheckExists{Record<br/>Exists?}
    
    CheckExists -->|No| Show404[Show Record Not Found]
    Show404 --> End2([End])
    
    CheckExists -->|Yes| InitPDF[Initialize PDF Document]
    InitPDF --> AddHeader[Add Report Header]
    AddHeader --> AddPatient[Add Patient Information]
    AddPatient --> AddAI[Add AI Analysis Results]
    
    AddAI --> CheckReviewed{Doctor<br/>Reviewed?}
    
    CheckReviewed -->|Yes| AddDoctor[Add Doctor Review Section]
    AddDoctor --> AddDiagnosis[Add Diagnosis & Comments]
    AddDiagnosis --> AddRecommendations
    
    CheckReviewed -->|No| AddRecommendations[Add AI Recommendations]
    
    AddRecommendations --> AddImage[Add ECG Image]
    AddImage --> AddDisclaimer[Add Medical Disclaimer]
    AddDisclaimer --> AddFooter[Add Footer & Metadata]
    
    AddFooter --> SavePDF[Save PDF to Storage]
    SavePDF --> UpdateDB[Update Database with PDF Path]
    UpdateDB --> ShowSuccess[Show Success Message]
    ShowSuccess --> OfferDownload[Offer Download Button]
    OfferDownload --> End3([Report Generated])
```

---

## 9. ADD FEEDBACK - Sequence Diagram

```mermaid
sequenceDiagram
    actor Patient
    participant Frontend
    participant PatientController
    participant Database
    participant Doctor
    
    Patient->>Frontend: Navigate to Feedback
    Frontend->>PatientController: GET /api/patient/doctors
    PatientController->>Database: Get Consulted Doctors
    Database-->>PatientController: Doctor List
    PatientController-->>Frontend: Doctors
    Frontend-->>Patient: Show Doctor List
    
    Patient->>Frontend: Select Doctor
    Patient->>Frontend: Enter Rating (1-5 stars)
    Patient->>Frontend: Enter Comment
    Patient->>Frontend: Click Submit
    
    Frontend->>Frontend: Validate Input
    Frontend->>PatientController: POST /api/patient/feedback
    
    PatientController->>Database: Check Consultation Exists
    
    alt No Consultation Found
        Database-->>PatientController: No Consultation
        PatientController-->>Frontend: 400 Cannot Review
        Frontend-->>Patient: You Haven't Consulted This Doctor
    else Consultation Exists
        Database-->>PatientController: Consultation Found
        PatientController->>Database: Create Feedback Record
        Database-->>PatientController: Feedback Created
        
        PatientController->>Database: Update Doctor Rating
        Database-->>PatientController: Rating Updated
        
        PatientController-->>Frontend: 201 Feedback Submitted
        Frontend-->>Patient: Thank You for Your Feedback
    end
```

---

## 10. ADD FEEDBACK - Activity Diagram

```mermaid
flowchart TD
    Start([Patient Opens Feedback]) --> LoadDoctors[Load Consulted Doctors]
    LoadDoctors --> ShowList[Display Doctor List]
    ShowList --> SelectDoctor[Select Doctor to Review]
    SelectDoctor --> EnterRating[Enter Rating 1-5 Stars]
    EnterRating --> EnterComment[Enter Comment Optional]
    EnterComment --> ClickSubmit[Click Submit]
    
    ClickSubmit --> Validate{Input<br/>Valid?}
    
    Validate -->|No| ShowError[Show Validation Error]
    ShowError --> EnterRating
    
    Validate -->|Yes| CheckConsultation{Has Consulted<br/>This Doctor?}
    
    CheckConsultation -->|No| ShowNotConsulted[Show Cannot Review Message]
    ShowNotConsulted --> End1([End])
    
    CheckConsultation -->|Yes| CreateFeedback[Create Feedback Record]
    CreateFeedback --> UpdateRating[Update Doctor's Average Rating]
    UpdateRating --> SetPending[Set Approved = False<br/>Pending Moderation]
    SetPending --> ShowSuccess[Show Success Message]
    ShowSuccess --> End2([Feedback Submitted])
```

---

## 11. LODGE COMPLAINT - Sequence Diagram

```mermaid
sequenceDiagram
    actor Patient
    participant Frontend
    participant PatientController
    participant Database
    participant NotificationService
    participant Admin
    
    Patient->>Frontend: Click Lodge Complaint
    Frontend-->>Patient: Show Complaint Form
    
    Patient->>Frontend: Select Category
    Patient->>Frontend: Enter Subject
    Patient->>Frontend: Enter Description
    Patient->>Frontend: Select Complained About (Optional)
    Patient->>Frontend: Click Submit
    
    Frontend->>Frontend: Validate Form
    Frontend->>PatientController: POST /api/patient/complaints
    
    PatientController->>Database: Create Complaint Record
    Database-->>PatientController: Complaint ID: 456
    
    PatientController->>NotificationService: Notify Admin
    NotificationService->>Admin: New Complaint Alert
    
    PatientController-->>Frontend: 201 Complaint Submitted
    Frontend-->>Patient: Complaint Submitted Successfully<br/>Tracking ID: 456
```

---

## 12. LODGE COMPLAINT - Activity Diagram

```mermaid
flowchart TD
    Start([Patient Clicks Lodge Complaint]) --> ShowForm[Display Complaint Form]
    ShowForm --> SelectCategory[Select Category<br/>Service/Technical/Doctor/Other]
    SelectCategory --> EnterSubject[Enter Subject]
    EnterSubject --> EnterDescription[Enter Detailed Description]
    EnterDescription --> SelectTarget[Select Complained About Optional]
    SelectTarget --> ClickSubmit[Click Submit]
    
    ClickSubmit --> Validate{Form<br/>Valid?}
    
    Validate -->|No| ShowErrors[Show Validation Errors]
    ShowErrors --> EnterSubject
    
    Validate -->|Yes| CreateComplaint[Create Complaint in Database]
    CreateComplaint --> SetStatus[Set Status = Open]
    SetStatus --> GenerateID[Generate Tracking ID]
    GenerateID --> NotifyAdmin[Notify Admin Team]
    NotifyAdmin --> ShowSuccess[Show Success + Tracking ID]
    ShowSuccess --> SendEmail[Send Confirmation Email]
    SendEmail --> End([Complaint Lodged])
```

---

## 13. UPDATE PROFILE - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant AuthController
    participant Database
    
    User->>Frontend: Navigate to Profile
    Frontend->>AuthController: GET /api/auth/me
    AuthController->>Database: Get User Data
    Database-->>AuthController: User Profile
    AuthController-->>Frontend: Profile Data
    Frontend-->>User: Display Current Profile
    
    User->>Frontend: Edit Profile Fields
    User->>Frontend: Click Save
    
    Frontend->>Frontend: Validate Changes
    Frontend->>AuthController: PUT /api/auth/me
    
    AuthController->>Database: Update User Record
    Database-->>AuthController: Updated
    
    AuthController->>Database: Get Updated User
    Database-->>AuthController: Updated Profile
    
    AuthController-->>Frontend: 200 OK + Updated Data
    Frontend->>Frontend: Update Local State
    Frontend-->>User: Profile Updated Successfully
```

---

## 14. UPDATE PROFILE - Activity Diagram

```mermaid
flowchart TD
    Start([User Opens Profile]) --> LoadProfile[Load Current Profile Data]
    LoadProfile --> DisplayProfile[Display Profile Information]
    DisplayProfile --> ClickEdit[Click Edit Button]
    ClickEdit --> EnableEdit[Enable Edit Mode]
    EnableEdit --> ModifyFields[Modify Profile Fields]
    ModifyFields --> ClickSave[Click Save]
    
    ClickSave --> Validate{Changes<br/>Valid?}
    
    Validate -->|No| ShowErrors[Show Validation Errors]
    ShowErrors --> ModifyFields
    
    Validate -->|Yes| CheckPassword{Password<br/>Field Changed?}
    
    CheckPassword -->|Yes| VerifyOldPassword{Old Password<br/>Correct?}
    VerifyOldPassword -->|No| ShowPasswordError[Show Incorrect Password]
    ShowPasswordError --> ModifyFields
    VerifyOldPassword -->|Yes| HashNewPassword[Hash New Password]
    HashNewPassword --> UpdateDB
    
    CheckPassword -->|No| UpdateDB[Update Database]
    
    UpdateDB --> RefreshToken[Refresh User Token]
    RefreshToken --> UpdateLocalState[Update Local State]
    UpdateLocalState --> ShowSuccess[Show Success Message]
    ShowSuccess --> End([Profile Updated])
```

---

## 15. VIEW HISTORY (ECG Records) - Sequence Diagram

```mermaid
sequenceDiagram
    actor Patient
    participant Frontend
    participant PatientController
    participant Database
    
    Patient->>Frontend: Navigate to History
    Frontend->>PatientController: GET /api/patient/ecg-records
    
    PatientController->>Database: Query ECG Records<br/>WHERE patient_id = current_user
    Database-->>PatientController: List of ECG Records
    
    PatientController-->>Frontend: ECG Records + Pagination
    Frontend-->>Patient: Display ECG History List
    
    Patient->>Frontend: Click on Specific ECG
    Frontend->>PatientController: GET /api/ecg/records/123
    
    PatientController->>Database: Get ECG Record Details
    Database-->>PatientController: Full ECG Record
    
    PatientController-->>Frontend: ECG Details
    Frontend-->>Patient: Show Full Analysis,<br/>Doctor Review, Prescription
```

---

## 16. VIEW HISTORY - Activity Diagram

```mermaid
flowchart TD
    Start([Patient Opens History]) --> LoadRecords[Load ECG Records from DB]
    LoadRecords --> CheckRecords{Has<br/>Records?}
    
    CheckRecords -->|No| ShowEmpty[Show No Records Message]
    ShowEmpty --> OfferUpload[Offer Upload ECG Button]
    OfferUpload --> End1([End])
    
    CheckRecords -->|Yes| DisplayList[Display ECG List<br/>Sorted by Date]
    DisplayList --> ApplyFilters{Apply<br/>Filters?}
    
    ApplyFilters -->|Yes| FilterRecords[Filter by Status/Date]
    FilterRecords --> DisplayList
    
    ApplyFilters -->|No| SelectRecord[Click on ECG Record]
    SelectRecord --> LoadDetails[Load Full Details]
    LoadDetails --> ShowDetails[Display AI Analysis]
    
    ShowDetails --> CheckReviewed{Doctor<br/>Reviewed?}
    
    CheckReviewed -->|Yes| ShowDoctorReview[Show Doctor Diagnosis]
    ShowDoctorReview --> CheckPrescription{Has<br/>Prescription?}
    
    CheckReviewed -->|No| ShowPending[Show Pending Review]
    ShowPending --> End2([End])
    
    CheckPrescription -->|Yes| ShowPrescription[Show Prescription Details]
    ShowPrescription --> OfferDownload[Offer Download Report]
    
    CheckPrescription -->|No| OfferDownload
    
    OfferDownload --> End3([Details Displayed])
```

---

## 17. RESOLVE COMPLAINT (Admin) - Sequence Diagram

```mermaid
sequenceDiagram
    actor Admin
    participant Frontend
    participant AdminController
    participant Database
    participant NotificationService
    participant Patient
    
    Admin->>Frontend: Navigate to Complaints
    Frontend->>AdminController: GET /api/admin/complaints
    
    AdminController->>Database: Get All Complaints
    Database-->>AdminController: Complaint List
    
    AdminController-->>Frontend: Complaints
    Frontend-->>Admin: Display Complaint List
    
    Admin->>Frontend: Click on Complaint
    Frontend->>AdminController: GET /api/admin/complaints/456
    AdminController->>Database: Get Complaint Details
    Database-->>AdminController: Full Complaint
    AdminController-->>Frontend: Complaint Details
    Frontend-->>Admin: Show Complaint Details
    
    Admin->>Frontend: Enter Response
    Admin->>Frontend: Change Status to Resolved
    Admin->>Frontend: Click Save
    
    Frontend->>AdminController: PUT /api/admin/complaints/456
    
    AdminController->>Database: Update Complaint<br/>(Status, Response, Resolved By, Resolved At)
    Database-->>AdminController: Updated
    
    AdminController->>NotificationService: Notify Patient
    NotificationService->>Patient: Complaint Resolved Notification
    
    AdminController-->>Frontend: 200 OK
    Frontend-->>Admin: Complaint Resolved Successfully
```

---

## 18. RESOLVE COMPLAINT - Activity Diagram

```mermaid
flowchart TD
    Start([Admin Opens Complaints]) --> LoadComplaints[Load All Complaints]
    LoadComplaints --> FilterStatus[Filter by Status<br/>Open/In Progress/Resolved]
    FilterStatus --> DisplayList[Display Complaint List]
    DisplayList --> SelectComplaint[Select Complaint to Review]
    SelectComplaint --> LoadDetails[Load Complaint Details]
    LoadDetails --> ReviewComplaint[Review Complaint Description]
    
    ReviewComplaint --> CheckCategory{Complaint<br/>Category?}
    
    CheckCategory -->|Technical| AssignTech[Assign to Tech Team]
    CheckCategory -->|Doctor| InvestigateDoctor[Investigate Doctor]
    CheckCategory -->|Service| ReviewService[Review Service Issue]
    CheckCategory -->|Other| ReviewOther[Review General Issue]
    
    AssignTech --> TakeAction
    InvestigateDoctor --> TakeAction
    ReviewService --> TakeAction
    ReviewOther --> TakeAction[Take Appropriate Action]
    
    TakeAction --> EnterResponse[Enter Admin Response]
    EnterResponse --> ChangeStatus[Change Status to Resolved]
    ChangeStatus --> SaveChanges[Save Changes to Database]
    SaveChanges --> NotifyPatient[Send Notification to Patient]
    NotifyPatient --> SendEmail[Send Resolution Email]
    SendEmail --> UpdateMetrics[Update Admin Metrics]
    UpdateMetrics --> End([Complaint Resolved])
```

---

## 19. VIEW REPORT - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant ECGController
    participant Database
    participant FileStorage
    
    User->>Frontend: Navigate to ECG Details
    Frontend->>ECGController: GET /api/ecg/records/123
    
    ECGController->>Database: Get ECG Record
    Database-->>ECGController: ECG Record
    
    ECGController-->>Frontend: ECG Details
    Frontend-->>User: Display ECG Information
    
    User->>Frontend: Click View Report
    
    alt Report Exists
        Frontend->>ECGController: GET /api/ecg/reports/123/download
        ECGController->>Database: Check Report Path
        Database-->>ECGController: Report Path
        ECGController->>FileStorage: Get PDF File
        FileStorage-->>ECGController: PDF File
        ECGController-->>Frontend: PDF Stream
        Frontend-->>User: Display/Download PDF
    else Report Not Generated
        Frontend-->>User: Report Not Available<br/>Offer Generate Button
        User->>Frontend: Click Generate Report
        Frontend->>ECGController: POST /api/ecg/records/123/generate-report
        Note over ECGController: Generate Report Process
        ECGController-->>Frontend: Report Generated
        Frontend-->>User: Report Ready for Download
    end
```

---

## 20. VIEW FEEDBACK (Doctor) - Sequence Diagram

```mermaid
sequenceDiagram
    actor Doctor
    participant Frontend
    participant DoctorController
    participant Database
    
    Doctor->>Frontend: Navigate to Feedback
    Frontend->>DoctorController: GET /api/doctor/feedback
    
    DoctorController->>Database: Query Approved Feedback<br/>WHERE reviewee_id = doctor_id
    Database-->>DoctorController: Feedback List
    
    DoctorController->>Database: Calculate Average Rating
    Database-->>DoctorController: Average Rating
    
    DoctorController-->>Frontend: Feedback + Stats
    Frontend-->>Doctor: Display Feedback List<br/>Average Rating: 4.5/5
    
    Doctor->>Frontend: Filter by Rating/Date
    Frontend->>Frontend: Apply Filters
    Frontend-->>Doctor: Filtered Feedback
```

---

## 21. LOGOUT - Sequence Diagram

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant AuthController
    participant SessionService
    participant Database
    
    User->>Frontend: Click Logout
    Frontend->>Frontend: Show Confirmation Dialog
    User->>Frontend: Confirm Logout
    
    Frontend->>AuthController: POST /api/auth/logout
    
    AuthController->>SessionService: Invalidate Token
    SessionService->>Database: Add Token to Blacklist
    Database-->>SessionService: Token Blacklisted
    SessionService-->>AuthController: Session Ended
    
    AuthController-->>Frontend: 200 Logout Successful
    
    Frontend->>Frontend: Clear Local Storage
    Frontend->>Frontend: Clear Session Data
    Frontend->>Frontend: Reset State
    Frontend-->>User: Redirect to Login Page
```

---

## 22. LOGOUT - Activity Diagram

```mermaid
flowchart TD
    Start([User Clicks Logout]) --> ShowConfirm[Show Confirmation Dialog]
    ShowConfirm --> UserConfirm{User<br/>Confirms?}
    
    UserConfirm -->|No| Cancel[Cancel Logout]
    Cancel --> End1([Stay Logged In])
    
    UserConfirm -->|Yes| InvalidateToken[Invalidate JWT Token]
    InvalidateToken --> BlacklistToken[Add Token to Blacklist]
    BlacklistToken --> ClearLocal[Clear Local Storage]
    ClearLocal --> ClearSession[Clear Session Data]
    ClearSession --> ResetState[Reset Application State]
    ResetState --> Redirect[Redirect to Login Page]
    Redirect --> End2([Logged Out])
```

---

## 23. ADD DOCTOR (Admin) - Sequence Diagram

```mermaid
sequenceDiagram
    actor Admin
    participant Frontend
    participant AdminController
    participant Database
    participant EmailService
    participant Doctor
    
    Admin->>Frontend: Navigate to Add Doctor
    Frontend-->>Admin: Show Doctor Form
    
    Admin->>Frontend: Fill Doctor Details
    Admin->>Frontend: Upload Credentials (Optional)
    Admin->>Frontend: Click Add Doctor
    
    Frontend->>Frontend: Validate Form
    Frontend->>AdminController: POST /api/admin/users
    
    AdminController->>Database: Check Email Exists
    
    alt Email Exists
        Database-->>AdminController: Email Found
        AdminController-->>Frontend: 400 Email Already Exists
        Frontend-->>Admin: Email Already Registered
    else Email Available
        Database-->>AdminController: Email Available
        AdminController->>AdminController: Hash Temporary Password
        AdminController->>Database: Create Doctor User<br/>(is_approved = True, is_active = True)
        Database-->>AdminController: Doctor Created
        
        AdminController->>EmailService: Send Welcome Email<br/>with Temporary Password
        EmailService->>Doctor: Welcome Email
        
        AdminController-->>Frontend: 201 Doctor Added
        Frontend-->>Admin: Doctor Added Successfully
    end
```

---

## 24. ADD USER (Admin) - Activity Diagram

```mermaid
flowchart TD
    Start([Admin Clicks Add User]) --> SelectType[Select User Type<br/>Patient/Doctor/Admin]
    SelectType --> FillForm[Fill User Details Form]
    FillForm --> UploadDocs{Upload<br/>Documents?}
    
    UploadDocs -->|Yes Doctor| UploadCredentials[Upload Doctor Credentials]
    UploadCredentials --> ClickSubmit
    
    UploadDocs -->|No| ClickSubmit[Click Submit]
    
    ClickSubmit --> Validate{Form<br/>Valid?}
    
    Validate -->|No| ShowErrors[Show Validation Errors]
    ShowErrors --> FillForm
    
    Validate -->|Yes| CheckEmail{Email<br/>Exists?}
    
    CheckEmail -->|Yes| EmailError[Show Email Already Exists]
    EmailError --> FillForm
    
    CheckEmail -->|No| GeneratePassword[Generate Temporary Password]
    GeneratePassword --> HashPassword[Hash Password]
    HashPassword --> CreateUser[Create User in Database]
    CreateUser --> SetActive[Set Active = True<br/>Set Approved = True]
    SetActive --> SendWelcome[Send Welcome Email<br/>with Temp Password]
    SendWelcome --> ShowSuccess[Show Success Message]
    ShowSuccess --> End([User Added])
```

---

## 25. DOCTOR PRESCRIPTION - Sequence Diagram

```mermaid
sequenceDiagram
    actor Doctor
    participant Frontend
    participant DoctorController
    participant Database
    participant NotificationService
    participant Patient
    
    Doctor->>Frontend: Review ECG Record
    Frontend-->>Doctor: Show ECG Analysis
    
    Doctor->>Frontend: Click Create Prescription
    Frontend-->>Doctor: Show Prescription Form
    
    Doctor->>Frontend: Enter Diagnosis
    Doctor->>Frontend: Add Medications
    Doctor->>Frontend: Enter Instructions
    Doctor->>Frontend: Add Lifestyle Recommendations
    Doctor->>Frontend: Set Follow-up Date
    Doctor->>Frontend: Click Save
    
    Frontend->>Frontend: Validate Form
    Frontend->>DoctorController: POST /api/doctor/prescriptions
    
    DoctorController->>Database: Create Prescription Record
    Database-->>DoctorController: Prescription ID: 789
    
    DoctorController->>Database: Link to ECG Record
    Database-->>DoctorController: Linked
    
    DoctorController->>NotificationService: Notify Patient
    NotificationService->>Patient: New Prescription Alert
    
    DoctorController-->>Frontend: 201 Prescription Created
    Frontend-->>Doctor: Prescription Saved Successfully
    
    Doctor->>Frontend: Click Generate Prescription PDF
    Frontend->>DoctorController: POST /api/doctor/prescriptions/789/generate-pdf
    Note over DoctorController: Generate PDF Process
    DoctorController-->>Frontend: PDF Ready
    Frontend-->>Doctor: Download Prescription PDF
```

---

## 26. DOCTOR PRESCRIPTION - Activity Diagram

```mermaid
flowchart TD
    Start([Doctor Reviews ECG]) --> ViewAnalysis[View AI Analysis Results]
    ViewAnalysis --> ClickPrescription[Click Create Prescription]
    ClickPrescription --> EnterDiagnosis[Enter Diagnosis]
    EnterDiagnosis --> AddMedications[Add Medications]
    
    AddMedications --> AddMed{Add Another<br/>Medication?}
    AddMed -->|Yes| EnterMedDetails[Enter Medicine Name, Dosage,<br/>Frequency, Duration]
    EnterMedDetails --> AddMedications
    
    AddMed -->|No| EnterInstructions[Enter General Instructions]
    EnterInstructions --> AddLifestyle[Add Lifestyle Recommendations]
    AddLifestyle --> SetFollowUp[Set Follow-up Date]
    SetFollowUp --> ClickSave[Click Save]
    
    ClickSave --> Validate{Form<br/>Valid?}
    
    Validate -->|No| ShowErrors[Show Validation Errors]
    ShowErrors --> EnterDiagnosis
    
    Validate -->|Yes| CreatePrescription[Create Prescription in DB]
    CreatePrescription --> LinkToECG[Link to ECG Record]
    LinkToECG --> SetStatus[Set Status = Active]
    SetStatus --> NotifyPatient[Notify Patient]
    NotifyPatient --> GeneratePDF[Generate Prescription PDF]
    GeneratePDF --> ShowSuccess[Show Success Message]
    ShowSuccess --> End([Prescription Created])
```

---

## 📋 Summary of All Diagrams

### Sequence Diagrams (11):
1. Login
2. Registration
3. Disease Prediction (ECG Analysis)
4. Generate Report
5. Add Feedback
6. Lodge Complaint
7. Update Profile
8. View History
9. Resolve Complaint (Admin)
10. View Report
11. View Feedback (Doctor)
12. Logout
13. Add Doctor (Admin)
14. Doctor Prescription

### Activity Diagrams (12):
1. Login
2. Registration
3. Disease Prediction
4. Generate Report
5. Add Feedback
6. Lodge Complaint
7. Update Profile
8. View History
9. Resolve Complaint
10. Logout
11. Add User (Admin)
12. Doctor Prescription

---

**Total: 26 Detailed Diagrams Ready for Copy-Paste to https://mermaid.live/**

Each diagram can be copied individually and pasted into Mermaid Live Editor for visualization and export as PNG/SVG.
