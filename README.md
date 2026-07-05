# ❤️ Cardiac AI — AI-Powered ECG Analysis & Heart Health Platform

An AI-assisted, doctor-validated cardiac care platform built for markets most health-tech products ignore. Patients get instant ECG analysis, camera-based heart rate monitoring, and emergency response tools — all reviewed and signed off by verified doctors, in English, Urdu, Arabic, or Hindi.

**📦 Latest Release:** [Download the latest APK](https://github.com/mohsinkhawaja/heart_disease_prediction_app/releases/latest)

---

## 🎯 Project Goal

Heart disease is one of the leading causes of death in South Asia, and a large share of patients never get timely access to a cardiologist. This project closes part of that gap: a mobile-first platform where a patient can upload an ECG image and get an AI-powered read in seconds, backed by a real doctor's review — not a black-box diagnosis.

The platform is built end-to-end as a solo engineering effort: a Flutter mobile app, a FastAPI backend, a PyTorch ML pipeline, and full production infrastructure (auth, storage, migrations, moderation, analytics) — designed to be demo-ready for investors, clinics, and telehealth platforms evaluating it for acquisition or licensing.

**Core principle:** AI-assisted, doctor-validated. The model classifies; a verified human doctor confirms and prescribes.

---

## 👥 Roles & Feature Sets

The app ships three fully built role flows, each with its own dashboard, permissions, and capabilities.

### 🧑‍⚕️ Patient
- **ECG image upload & AI classification** — upload an ECG photo and get an instant classification into one of four cardiac categories (Normal / Abnormal Heartbeat / History of MI / Myocardial Infarction) via a PyTorch ResNet18 model
- **Camera-based heart rate monitor** — no wearable required; extracts BPM and heart rate variability from fingertip PPG signal captured via the phone camera, and flags bradycardia, tachycardia, or irregular rhythm
- **Emergency SOS** — one-tap alert that emails the patient's assigned doctor a live GPS location (Google Maps link) for urgent situations
- **Symptom checker** — guided intake that also pre-fills priority/urgency flags on submitted ECG uploads
- **Digital prescriptions & PDF reports** — receive doctor-reviewed prescriptions and download official PDF ECG reports
- **Multilingual UI** — full support for English, Urdu, Arabic, and Hindi, including right-to-left (RTL) layout

### 🩺 Doctor
- **Credential verification** — doctors upload licensing/credential documents for admin approval before they can practice on the platform
- **Review queue** — view incoming patient ECG submissions and AI classification results
- **Digital prescriptions** — issue and sign off on prescriptions tied to each patient case
- **Real-time notifications** — WebSocket-based alerts for new cases and SOS triggers from assigned patients
- **Patient history access** — review a patient's prior ECG results and symptom reports

### 🛡️ Admin
- **Doctor approval workflow** — review and approve/reject doctor credential submissions
- **Moderation tools** — handle complaints and flagged content across the platform
- **Real-time analytics dashboard** — platform-wide usage and health metrics
- **Data export** — CSV/ZIP export tools for platform data
- **Audit logging** — full audit trail middleware across sensitive actions

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter (GetX for state management, routing, DI & translations) |
| **Backend** | FastAPI (Python), WebSockets for real-time notifications |
| **Database** | PostgreSQL, Alembic migrations |
| **Machine Learning** | PyTorch, ResNet18 (CUDA-accelerated with CPU fallback) |
| **Auth** | JWT, Google OAuth, OTP-based password reset, `flutter_secure_storage` on-device |
| **File Storage** | Cloudflare R2 (S3-compatible) |
| **PDF Generation** | ReportLab |
| **Security/Infra Middleware** | Rate limiting, CORS, trusted hosts, audit logging |

### Deployment
| Component | Platform |
|---|---|
| Backend (FastAPI, Docker) | [Render](https://render.com) — free web service |
| Database | [Neon](https://neon.tech) — free serverless PostgreSQL |
| File storage | [Cloudflare R2](https://www.cloudflare.com/products/r2/) — 10GB free tier |
| Mobile builds | GitHub Actions → auto-published to GitHub Releases |

---

## 📲 Getting Started

The latest signed Android APK is always available from GitHub Releases:

**[⬇️ Download Latest Release](https://github.com/mohsinkhawaja/heart_disease_prediction_app/releases/latest)**

> Note: this is a debug-signed sideload build, not a Play Store distribution — enable "install from unknown sources" on your Android device to install it.

---

## 🤝 Interested in this project?

This platform is open to:
- **Investors & funding partners** interested in accessible digital health for emerging markets
- **Clinics, hospitals & telehealth platforms** looking to acquire or license a ready-built solution
- **Cardiologists & healthtech collaborators** who want to help push clinical validation further

Feel free to open an issue or reach out directly for a live demo and technical walkthrough.

---

*Built solo, end-to-end — frontend, backend, ML pipeline, and infrastructure.*
