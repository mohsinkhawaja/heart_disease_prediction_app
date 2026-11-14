"""
FastAPI main application entry point for ECG Analysis System
"""
from fastapi import FastAPI, HTTPException, Request, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse, JSONResponse  # <-- Added JSONResponse
import uvicorn
import os
import logging
from contextlib import asynccontextmanager

from app.core.config import settings
from app.core.database import engine, Base
try:
    # Prefer route modules if present
    from app.routes import auth, patient, ecg, doctor, admin, doctor_documents
    # complaint/feedback may live under app.routes or app.api; import below
    complaint = None
    feedback = None
except Exception:
    # Fallback to api package
    from app.routes import auth, patient, ecg, doctor, admin, doctor_documents
from app.models.audit_log import AuditLog
from app.core.database import SessionLocal
from jose import jwt, JWTError
from collections import defaultdict
import time

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Lifespan context manager for startup and shutdown events"""
    # Startup
    logger.info("Starting up ECG Analysis System...")
    
    # Create database tables
    try:
        Base.metadata.create_all(bind=engine)
        logger.info("Database tables created successfully")
    except Exception as e:
        logger.error(f"Error creating database tables: {e}")
    
    # Create upload directories
    os.makedirs("ecg_images", exist_ok=True)
    os.makedirs("reports", exist_ok=True)
    os.makedirs("uploads/profile_pictures", exist_ok=True)
    logger.info("Upload directories created")
    
    yield
    
    # Shutdown
    logger.info("Shutting down ECG Analysis System...")

# Create FastAPI app
app = FastAPI(
    title="ECG Analysis System API",
    description="AI-powered ECG analysis system with role-based access for patients, doctors, and administrators",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan
)

# Simple in-memory rate limiter (IP based): allow 100 requests / 60s window
RATE_LIMIT = 100
RATE_WINDOW = 60
request_counts = defaultdict(list)  # ip -> [timestamps]

@app.middleware("http")
async def rate_limit_middleware(request: Request, call_next):
    client_ip = request.client.host if request.client else 'unknown'
    now = time.time()
    bucket = request_counts[client_ip]
    # purge old
    cutoff = now - RATE_WINDOW
    while bucket and bucket[0] < cutoff:
        bucket.pop(0)
    if len(bucket) >= RATE_LIMIT:
        return JSONResponse(status_code=429, content={"detail": "Rate limit exceeded"})
    bucket.append(now)
    return await call_next(request)

# Add CORS middleware. ALLOWED_ORIGINS env var controls this; defaults to "*"
# for local development. allow_credentials with a wildcard origin is invalid
# per the CORS spec anyway, so locking this down also fixes credentialed
# requests once ALLOWED_ORIGINS is set to real origin(s) in production.
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Add trusted host middleware for security. ALLOWED_HOSTS env var controls this.
app.add_middleware(
    TrustedHostMiddleware,
    allowed_hosts=settings.TRUSTED_HOSTS
)

# Mount static files. These directories do not exist in a fresh Git clone.
for directory in ("ecg_images", "reports", "uploads/profile_pictures"):
    os.makedirs(directory, exist_ok=True)
app.mount("/static", StaticFiles(directory="ecg_images"), name="static")
app.mount("/reports", StaticFiles(directory="reports"), name="reports")
os.makedirs("uploads/profile_pictures", exist_ok=True)
app.mount("/profile_pictures", StaticFiles(directory="uploads/profile_pictures"), name="profile_pictures")

# Include routers
app.include_router(auth.router, prefix="/api/auth", tags=["Auth"])
app.include_router(patient.router, prefix="/api/patient", tags=["Patient"])
app.include_router(ecg.router, prefix="/api/ecg", tags=["ECG"])
app.include_router(doctor.router, prefix="/api/doctor", tags=["Doctor"])
app.include_router(admin.router, prefix="/api/admin", tags=["Admin"])
# complaint and feedback routers are implemented under app.api; import if available
try:
    from app.api.complaints import router as complaints_router
    app.include_router(complaints_router)
except Exception:
    pass

try:
    from app.api.feedback import router as feedback_router
    app.include_router(feedback_router)
except Exception:
    pass

app.include_router(doctor_documents.router, prefix="/api/doctor-documents", tags=["Doctor Documents"])

from app.routes.heart_rate import router as heart_rate_router
app.include_router(heart_rate_router, prefix="/api/heart-rate", tags=["Heart Rate"])
try:
    app.include_router(doctor_documents.admin_router, prefix="/api/admin/documents", tags=["Admin Documents"])
except Exception:
    # admin_router may not be present; ignore if missing
    pass

@app.middleware("http")
async def audit_middleware(request: Request, call_next):
    response = None
    status_code = 500
    try:
        response = await call_next(request)
        status_code = response.status_code
        return response
    finally:
        try:
            db = SessionLocal()
            user_id = None
            auth_header = request.headers.get('authorization')
            if auth_header and auth_header.lower().startswith('bearer '):
                token = auth_header.split(' ',1)[1]
                try:
                    payload = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
                    user_id = int(payload.get('sub')) if payload.get('sub') else None
                except JWTError:
                    user_id = None
            log = AuditLog(
                user_id=user_id,
                action="request",
                resource=str(request.url.path),
                method=request.method,
                status_code=status_code,
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get('user-agent'),
                details={"query": dict(request.query_params)}
            )
            db.add(log)
            db.commit()
        except Exception:
            pass
        finally:
            if 'db' in locals():
                db.close()

@app.get("/")
async def root():
    """Root endpoint returning API information"""
    return {
        "message": "ECG Analysis System API",
        "version": "1.0.0",
        "status": "running",
        "endpoints": {
            "docs": "/docs",
            "redoc": "/redoc",
            "auth": "/api/auth",
            "admin": "/api/admin",
            "doctor": "/api/doctor",
            "patient": "/api/patient",
            "ecg": "/api/ecg"
        }
    }

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "message": "ECG Analysis System is running"}

# WebSocket connection manager
class ConnectionManager:
    def __init__(self):
        self.active: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active.append(websocket)

    def disconnect(self, websocket: WebSocket):
        if websocket in self.active:
            self.active.remove(websocket)

    async def broadcast(self, message: dict):
        living = []
        for ws in self.active:
            try:
                await ws.send_json(message)
                living.append(ws)
            except Exception:
                pass
        self.active = living

manager = ConnectionManager()

@app.websocket("/ws/updates")
async def ws_updates(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            data = await websocket.receive_text()
            # Echo or handle subscription messages if needed
            await manager.broadcast({"type": "echo", "payload": data})
    except WebSocketDisconnect:
        manager.disconnect(websocket)

@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    """Global HTTP exception handler"""
    logger.error(f"HTTP {exc.status_code}: {exc.detail}")
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": True,
            "message": exc.detail,
            "path": str(request.url)
        }
    )

@app.exception_handler(Exception)
async def general_exception_handler(request: Request, exc: Exception):
    """Global exception handler for unexpected errors"""
    logger.error(f"Unexpected error: {str(exc)}")
    return JSONResponse(
        status_code=500,
        content={
            "error": True,
            "message": "Internal server error",
            "path": str(request.url)
        }
    )

if __name__ == "__main__":
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )