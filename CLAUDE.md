# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Full-stack healthcare app: Flutter mobile frontend + FastAPI backend. Patients upload ECG images → ResNet18 PyTorch AI classifies them → verified doctors review and prescribe. Three roles: Patient, Doctor, Admin. Additional features: camera-based PPG heart rate monitor, Emergency SOS, symptom checker, PDF reports, multilingual (EN/UR/AR/HI).

```
heart_disease_prediction_app/
├── frontend/    # Flutter app
└── backend/     # FastAPI + PyTorch
```

---

## Frontend (Flutter)

### Commands
```bash
cd frontend
flutter pub get                        # install / after adding packages
flutter run                            # run on connected device/emulator
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000   # physical device
flutter build apk                      # release Android APK
flutter test                           # all tests
flutter test test/widget_test.dart     # single test file
flutter analyze                        # lint / static analysis
```

### API base URL
Resolved in [lib/core/services/api_service.dart](frontend/lib/core/services/api_service.dart):
- `--dart-define=API_BASE_URL=...` overrides everything
- Android emulator default: `http://10.0.2.2:8000`
- iOS simulator / macOS: `http://localhost:8000`
- Web: `http://127.0.0.1:8000`
- Release: `https://your-production-url.com` (must be replaced before shipping)

### Architecture

**State management**: GetX. Controllers extend `GetxController`; reactive state uses `.obs`; services registered `permanent: true` in [lib/core/bindings/initial_bindings.dart](frontend/lib/core/bindings/initial_bindings.dart).

**Navigation**: GetX named routes. All routes are constants in [lib/routes/app_routes.dart](frontend/lib/routes/app_routes.dart) and registered with bindings in [lib/routes/app_pages.dart](frontend/lib/routes/app_pages.dart). Every new screen needs both.

**Feature structure** (`lib/features/`): MVVM per feature — `view/`, `viewmodel/` (GetxController), `binding/`. Adding a screen = create these three files + register in `app_pages.dart`.

**Core services** (`lib/core/services/`):
| Service | Responsibility |
|---|---|
| `ApiService` | JWT-authenticated HTTP client; all backend calls go through here |
| `AuthService` | Login/logout, current user, role checks, `changePassword` |
| `SessionService` | Secure token storage (`flutter_secure_storage`) |
| `WebSocketService` | Real-time notifications |
| `GoogleAuthService` | Google Sign-In |

**Translations**: GetX built-in system. All strings live in [lib/core/translations/app_translations.dart](frontend/lib/core/translations/app_translations.dart). Use `'key'.tr` in widgets. `Get.updateLocale(Locale(...))` switches language at runtime. Language preference persisted via `SharedPreferences` (`lang_code` / `lang_country`).

**RTL**: Handled automatically by Flutter when locale is `ar` or `ur`. `flutter_localizations` delegates are registered in `main.dart`.

### Key packages
- `get: ^4.7.2` — state, routing, DI, translations
- `camera: ^0.11.0` — camera stream for PPG heart rate
- `geolocator: ^13.0.0` — GPS for Emergency SOS
- `fl_chart` — waveform + trend charts
- `image_picker` — ECG image selection
- `flutter_secure_storage` — token storage
- `flutter_localizations` (SDK) — RTL + locale delegates

### Feature map

| Route constant | Screen | Notes |
|---|---|---|
| `heartRateMonitor` | Camera PPG monitor | 30s finger scan → BPM + HRV + rhythm |
| `heartRateHistory` | Past readings chart | Trend line + stats cards |
| `emergencySos` | SOS screen | 5s countdown → GPS alert → backend email |
| `symptomChecker` | Symptom triage form | Sets priority + symptoms before ECG upload |
| `ecgUpload` | ECG upload | Accepts `{priority_level, symptoms}` args from symptom checker |
| `ecgResults` | AI + doctor results | Has "Download PDF" button |
| `otpVerification` | OTP entry | Navigated to from `forgotPassword` |
| `resetPassword` | New password form | After OTP verified |
| `doctorPending` | Awaiting approval | Shown after doctor registers |
| `settings` | App settings | Language picker + change password + logout |
| `systemReports` | Admin stats | Real % trends from DB |
| `adminProfile` | Admin profile view | Edit name |
| `dataBackup` | Backup / export | UI only; exports TBD |

### PPG heart rate algorithm
`HeartRateMonitorViewModel` ([lib/features/heart_rate_monitor/](frontend/lib/features/heart_rate_monitor/)):
1. Camera stream → extract mean Y-plane brightness per frame
2. 30 s of samples → moving average (window=7) → zero-mean normalization
3. Peak detection with minimum inter-peak distance constraint
4. BPM from median inter-peak interval using actual timestamps
5. HRV = std dev of intervals; CV > 15% → `irregular` rhythm flag
6. Classification: `normal` / `bradycardia` (<60) / `tachycardia` (>100) / `irregular`

---

## Backend (FastAPI)

### Commands
```bash
cd backend
python -m venv venv
.\venv\Scripts\activate        # Windows
pip install -r requirements.txt
alembic upgrade head           # run DB migrations
uvicorn app.main:app --reload  # http://127.0.0.1:8000
pytest                         # run tests in tests/ (pytest not in requirements.txt — pip install pytest first)
pytest tests/test_predict_endpoint.py   # single test file
```

Swagger UI: `http://127.0.0.1:8000/docs`

### Environment variables (`.env`)
```env
DATABASE_URL=postgresql://user:password@localhost:5432/ecg_analysis
SECRET_KEY=<strong-random-key>
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
# SMTP (optional — without these, OTP codes are logged to console in dev)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your@email.com
SMTP_PASSWORD=app-password
EMAILS_FROM_EMAIL=your@email.com
```

### Architecture

**Entry point**: [app/main.py](backend/app/main.py) — rate limiting (100 req/60 s), CORS, trusted hosts, audit logging middleware, all routers mounted. CORS `allow_origins` and `TrustedHostMiddleware` `allowed_hosts` are both `["*"]` — must be locked down before production. The `complaints`/`feedback` routers are mounted from `app.api.*` inside `try/except` blocks (main.py:113-123) — they fail silently if missing, so a 404 there may mean the import failed rather than a routing bug.

**Route modules** (`app/routes/`):
| Module | Prefix | Key endpoints |
|---|---|---|
| `auth.py` | `/api/auth` | register, login (patient/doctor/admin), refresh, OTP flow, Google OAuth |
| `patient.py` | `/api/patient` | dashboard stats, ECG records, prescriptions, complaints, feedback, emergency alert |
| `doctor.py` | `/api/doctor` | dashboard, ECG reviews, prescriptions, patient list |
| `admin.py` | `/api/admin` | users, doctor approval, complaints, feedback, reports, real trend stats |
| `ecg.py` | `/api/ecg` | upload, analyze, records, generate-report (PDF), download |
| `doctor_documents.py` | `/api/doctor-documents` | upload/download doctor credentials |
| `heart_rate.py` | `/api/heart-rate` | save, history, latest, stats, delete |

**Auth guards** (`app/core/deps.py`): `get_current_active_user`, `get_current_patient_user`, `get_current_doctor_user`, `get_current_admin_user`.

**Email** (`app/core/email.py`): `send_otp_email()` and `send_doctor_approval_email()`. Both fall back to `logger.info` in dev when SMTP is unconfigured — OTP appears in the server log.

**Database models** (`app/models/`): `User`, `ECGRecord`, `Prescription`, `Complaint`, `Feedback`, `DoctorDocument`, `AuditLog`, `HeartRateRecord`.

**PDF service** (`app/services/pdf_service.py`): `PDFService.generate_ecg_report()` — reportlab, saves to `reports/` dir. Triggered by `POST /api/ecg/records/{id}/generate-report`, downloaded via `GET /api/ecg/reports/{id}/download`.

**ML pipeline** (`ai_models/ecg_predictor.py`): ResNet18 PyTorch, input 224×224 grayscale, 4 classes: `Normal`, `Abnormal Heartbeat`, `History of MI`, `Myocardial Infarction`. CUDA → CPU fallback.

### Emergency alert flow
`POST /api/patient/emergency-alert` (in `patient.py`):
1. Gets patient's GPS coords from request body
2. Queries most recent reviewed ECG to find assigned doctor
3. Sends email to doctor + admin with Google Maps link
4. Returns immediately (email is best-effort)

---

## ECG Analysis End-to-End

```
Patient picks image (image_picker)
  → ApiService.uploadEcg()  →  POST /api/ecg/upload
  → Backend saves to ecg_images/, creates ECGRecord
  → POST /api/ecg/analyze/{id}  →  ECGPredictor.predict()
  → AI result stored → returned to app → ECGResultsView
  → Doctor opens PendingReviewsView, selects record
  → PUT /api/doctor/ecg-records/{id}/review  →  doctor notes saved
  → Patient sees final result in ConsultationHistoryView
  → POST /api/ecg/records/{id}/generate-report  →  PDF created
  → GET  /api/ecg/reports/{id}/download  →  file streamed
```

## Role Permissions

| Feature | Patient | Doctor | Admin |
|---|---|---|---|
| Upload ECG / check heart rate | ✓ | | |
| View own ECG records + PDF | ✓ | | |
| Trigger Emergency SOS | ✓ | | |
| Review ECG, create prescription | | ✓ | |
| View assigned patients | | ✓ | |
| Approve/reject doctor accounts | | | ✓ |
| User management | | | ✓ |
| Complaint / feedback moderation | | | ✓ |
| System reports + data backup | | | ✓ |