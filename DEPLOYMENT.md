# Deployment Guide

This deploys the whole app for free:
- **Backend (FastAPI)** → [Render](https://render.com) free web service
- **Database (PostgreSQL)** → [Neon](https://neon.tech) free serverless Postgres
- **File storage** (ECG images, PDF reports, doctor documents, profile pictures) → [Cloudflare R2](https://www.cloudflare.com/products/r2/) free tier (10GB, S3-compatible)
- **Frontend (Flutter)** → release APK built by GitHub Actions, published to GitHub Releases

All the code/config for this is already in the repo (`render.yaml`, `backend/Dockerfile`, `backend/start.sh`, `.github/workflows/build-apk.yml`). The steps below are the parts that require clicking through each provider's dashboard — account creation and secret generation can't be automated.

**Do these in order** — each step's output feeds the next one.

---

## 1. Neon — database

1. Sign up at [neon.tech](https://neon.tech) (GitHub login works, no card required).
2. Create a new project (any name/region).
3. On the project dashboard, copy the **connection string** shown (starts with `postgresql://...`, includes `?sslmode=require` at the end). Save it — this is your `DATABASE_URL`.

## 2. Cloudflare R2 — file storage

1. Sign up at [dash.cloudflare.com](https://dash.cloudflare.com).
2. Go to **R2 Object Storage** in the sidebar → enable R2 if prompted.
3. **Create bucket** — name it e.g. `heartcare-uploads`. Note the **Account ID** shown on the R2 overview page.
4. Open the bucket → **Settings** → under **Public Access**, enable the `r2.dev` public development URL. Copy that URL (looks like `https://pub-xxxxxxxxxxxx.r2.dev`) — this is your `R2_PUBLIC_URL`. (Only avatars use this directly; ECG images/reports/doctor documents stay behind authenticated backend routes regardless.)
5. Go to **R2 → Manage API Tokens** → **Create API Token**. Permissions: **Object Read & Write**, scoped to your bucket. Create it and copy the **Access Key ID** and **Secret Access Key** immediately (the secret is shown once).

You now have: `R2_ACCOUNT_ID`, `R2_BUCKET_NAME`, `R2_PUBLIC_URL`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`.

## 3. Render — backend

1. Sign up at [render.com](https://render.com) with your GitHub account (no card required for the free tier).
2. **New** → **Blueprint** → select this repo (`mohsinkhawaja/heart_disease_prediction_app`). Render reads `render.yaml` automatically and proposes a service named `heart-disease-prediction-backend`.
3. Before deploying, Render will prompt for every env var marked `sync: false` in `render.yaml`. Fill in:
   - `DATABASE_URL` → the Neon connection string from step 1
   - `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`, `R2_PUBLIC_URL` → from step 2
   - `ALLOWED_ORIGINS` and `ALLOWED_HOSTS` → leave as `*` for the very first deploy (you don't know the final Render URL yet); **come back and tighten these in step 5**
   - SMTP vars → optional; leave blank to have OTP codes show up in the Render logs instead of being emailed
4. Deploy. Render will build the Docker image and run `start.sh` (which runs `alembic upgrade head` then starts the server). Watch the build logs — first build takes a few minutes (downloading the CPU-only PyTorch wheel is the slowest part, ~110MB).
5. Once live, Render shows your service URL (`https://heart-disease-prediction-backend-xxxx.onrender.com`). Visit `<that-url>/health` — you should get `{"status": "healthy", ...}`.
6. **Now lock down CORS**: in Render → your service → Environment, set:
   - `ALLOWED_HOSTS` → the hostname only, e.g. `heart-disease-prediction-backend-xxxx.onrender.com`
   - `ALLOWED_ORIGINS` → leave as `*` for now since the mobile app doesn't send a browser `Origin` header (CORS only affects browser clients) — only revisit this if you later add a web frontend.

**Known free-tier constraints, both expected:**
- The service spins down after 15 min idle; the next request takes 30-60s to wake it back up. Normal for Render free tier.
- 512MB RAM. PyTorch + ResNet18 inference should fit, but if you see out-of-memory errors in the logs, that's the free tier's ceiling — the paid $7/mo instance (2GB RAM) is the fix, not a code change.

## 4. GitHub Actions — build & publish the APK

1. In your GitHub repo: **Settings → Secrets and variables → Actions → Variables tab → New repository variable**.
2. Name: `API_BASE_URL`. Value: your Render URL from step 3.5 (e.g. `https://heart-disease-prediction-backend-xxxx.onrender.com`) — no trailing slash.
3. Go to **Actions** tab → **Build & Release Android APK** workflow → **Run workflow** (manual trigger). Or just push a tag (`git tag v1.0.0 && git push origin v1.0.0`) to trigger it automatically.
4. When it finishes, check **Releases** on the repo — the APK is attached there, downloadable and installable on any Android device (sideload — it's debug-signed, not Play Store distributed, which is fine for this purpose).

## 5. Verify end-to-end

- Install the APK on a phone (or emulator), register a patient account, upload an ECG image, confirm AI analysis runs and the result displays.
- Check Render logs to confirm the request landed and the model loaded.
- Confirm the uploaded image and any generated PDF report show up in your R2 bucket (Cloudflare dashboard → bucket → browse objects) — that's the persistence check that local-disk-only hosting would have failed.
- Try the admin data-export buttons and confirm a CSV/ZIP downloads.

If something doesn't work, the Render logs (Dashboard → your service → Logs) are the first place to look — paste the relevant error back and it's straightforward to debug from there.

---

## What's already handled in code (no action needed)

- `render.yaml` defines the Render service, Docker build, health check path, and the list of env vars to fill in.
- `backend/Dockerfile` + `backend/start.sh` build a CPU-only image and run migrations automatically on every deploy.
- `backend/app/services/storage_service.py` transparently switches between local disk (no R2 vars set) and R2 (all R2 vars set) — every upload/download route already uses it.
- `frontend`'s `ApiService.baseUrl` already supports `--dart-define=API_BASE_URL=...` as the highest-priority override, which is exactly what the GitHub Actions workflow passes at build time.
