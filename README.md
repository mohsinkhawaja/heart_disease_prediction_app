# Cardiac AI — Academic ECG Application

A software engineering project combining a Flutter client, a Python FastAPI API, database-backed records and a PyTorch ECG-image classifier. It includes patient, doctor-review and administration workflows in the source.

This is an academic/development prototype. The repository does not establish clinical accuracy, medical-device approval, production reliability or that every workflow is complete. Doctor-review screens are application workflows, not evidence of clinical validation. Use synthetic/non-sensitive test data when exploring the code.

## Repository map

| Folder | Purpose |
| --- | --- |
| `frontend/` | Flutter client, GetX state/routing, API integration and role-specific screens |
| `backend/app/` | FastAPI routes, SQLAlchemy models, authentication, file storage and services |
| `backend/ai_models/` | ECG preprocessing/inference code and included model checkpoints |
| `backend/alembic/` | Database migration history |
| `backend/tests/` | Existing backend tests and diagnostic scripts; inspect before running |
| `backend/scripts/` | Local database/admin/model utilities |

The `.pth` checkpoints are large, so cloning may take longer than for a typical Flutter-only repository. Training data and a reproducible full training pipeline are not claimed to be included.

## Requirements

- Git; Python **3.12** with virtual-environment support.
- Flutter **3.44.0** / Dart 3 for the reviewed client revision.
- A target device and its Flutter platform tools. Android needs the Android SDK; iOS needs macOS/Xcode.
- PostgreSQL for exercising the migration/deployment path. SQLite is available for a local API smoke run.

## 1. Download

```sh
git clone https://github.com/mohsinkhawaja/heart_disease_prediction_app.git
cd heart_disease_prediction_app
```

## 2. Run the backend locally

Open a terminal in `backend/`:

```sh
python -m venv .venv
```

Activate with `.venv\Scripts\Activate.ps1` on Windows PowerShell, or `source .venv/bin/activate` on macOS/Linux. You can also invoke the environment's Python directly if activation is restricted.

```sh
python -m pip install -r requirements.txt
```

Copy `.env.example` to `.env` using your file manager. The example uses a **local SQLite** file for a first smoke run. Generate a new secret:

```sh
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

Paste that generated value into your local `SECRET_KEY`. Do not commit `.env`. SMTP and R2 are optional; leave them unconfigured for an isolated local demo. Local files are written under the backend working directory.

```sh
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Open http://127.0.0.1:8000/health and http://127.0.0.1:8000/docs. Run from `backend/` so relative model, database and upload paths resolve correctly. Tables are created on startup for the local prototype. This does not mean every database-specific workflow has been verified on SQLite.

For PostgreSQL, set your own `DATABASE_URL` in `.env` and run `python -m alembic upgrade head` against an empty development database. Inspect the migration history before pointing it at existing data.

Optional local administrator: after creating tables, run `python scripts/create_admin.py`. It prompts for your own email/password without printing the password. It does not create a production service account automatically.

## 3. Run the Flutter client

Open another terminal:

```sh
cd frontend
flutter pub get
flutter devices
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Choose a device ID from `flutter devices`, or add `-d chrome` for a web preview. Use a reachable API address:

| Client target | Local backend address |
| --- | --- |
| Browser or desktop on the server computer | `http://127.0.0.1:8000` |
| Android emulator | `http://10.0.2.2:8000` |
| Physical phone | The development computer's LAN address; run the development API on `0.0.0.0` only when intentionally testing on that LAN |

For a fixed web origin, add `--web-port 8080` and include that origin in your local CORS configuration. Do not point a downloaded client at another person's production backend. Network permission/cleartext-HTTP policies vary by platform; use the platform's development setup or HTTPS where required.

## Configuration boundaries

- Email, Google OAuth, remote object storage and real device integrations need their own configuration and are not required merely to inspect the code.
- Model inference uses the included checkpoints; model loading or dependency failures must be surfaced as errors, not presented as medical conclusions.
- Debug APK/release links, if present under GitHub Releases, are separate artifacts and may represent an older commit. The source instructions above are the reproducible starting point.
- Local demo storage and defaults are not a production deployment/security review. Review authentication, access controls, storage, secrets, logging and model validation before any real-world deployment.

## Verification

Frontend checks:

```sh
cd frontend
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

Backend syntax check from `backend/`:

```sh
python -m compileall -q app ai_models
```

Use `/health` and `/docs` for a first local API smoke test. Existing `backend/tests/` includes diagnostic scripts with environment assumptions; do not run every script against a real database or production API. Passing source checks does not validate medical performance, external integrations or every mobile workflow.

See [backend/README.md](backend/README.md), [frontend/README.md](frontend/README.md), and the existing architecture documents for more detail. Deployment notes are historical guidance and must be rechecked against current provider behavior and your own account configuration.

Install the Flutter SDK in a path without spaces (for example `C:/dev/flutter`) to avoid Windows native-asset hook issues. Your project folder can remain separate from the SDK.

## Known implementation limits

The current `AudioService` includes simulated recording/playback behavior rather than a complete native audio capture pipeline. Provider integrations, clinical performance, notifications and device-specific workflows require separate validation. The setup guide describes a runnable development checkout; it does not assert that every feature is production-complete.
