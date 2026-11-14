# FastAPI backend

Start with the [repository quick start](../README.md). Run all commands from this `backend/` directory.

## Minimal local setup

1. Create/activate a Python 3.12 virtual environment.
2. Install `requirements.txt`. CPU PyTorch wheels are included; the download is substantial.
3. Copy `.env.example` to `.env`, generate a fresh `SECRET_KEY`, and retain the local SQLite URL for a smoke run.
4. Run `python -m uvicorn app.main:app --reload`.
5. Visit `/health` and `/docs` on http://127.0.0.1:8000.

The application creates local upload/report folders and development tables at startup. PostgreSQL users should configure `DATABASE_URL` and inspect/run `python -m alembic upgrade head` on an empty development database. SQLite smoke startup does not establish PostgreSQL migration compatibility.

## Important files

- `app/main.py`: ASGI application, middleware, routes and startup.
- `app/core/config.py`: settings loaded from the local `.env` and environment.
- `app/core/database.py`: SQLAlchemy engine/session configuration.
- `app/routes/`: active role/API routes.
- `app/services/`: authentication, storage, reports, ECG validation and ML service code.
- `ai_models/ecg_predictor.py`: model loader/preprocessing used by the ML service.
- `alembic/`: migration history.
- `scripts/create_admin.py`: interactive local admin creation after tables exist.

Optional R2/SMTP/OAuth values require your own provider configuration. Do not run diagnostic scripts against a production account. Keep `.env`, local databases, uploads, logs and keys outside Git. The project is an academic prototype and has no verified clinical deployment claim.
