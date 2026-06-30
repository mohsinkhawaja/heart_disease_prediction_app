"""
Configuration settings for the ECG Analysis System
"""
import os
from typing import List, Optional
from pydantic_settings import BaseSettings
from pydantic import validator
import secrets

class Settings(BaseSettings):
    """Application settings with environment variable support"""
    
    # API Settings
    API_V1_STR: str = "/api/v1"
    PROJECT_NAME: str = "ECG Analysis System"
    VERSION: str = "1.0.0"
    
    # Security Settings
    SECRET_KEY: str = os.getenv("SECRET_KEY", secrets.token_urlsafe(32))
    ALGORITHM: str = os.getenv("ALGORITHM", "HS256")
    ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30"))
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7
    
    # Database Settings
    DATABASE_URL: Optional[str] = os.getenv("DATABASE_URL")
    POSTGRES_SERVER: str = os.getenv("PGHOST", "localhost")
    POSTGRES_USER: str = os.getenv("PGUSER", "postgres")
    POSTGRES_PASSWORD: str = os.getenv("PGPASSWORD", "password")
    POSTGRES_DB: str = os.getenv("PGDATABASE", "ecg_analysis")
    POSTGRES_PORT: str = os.getenv("PGPORT", "5432")
    
    # SQLite fallback for development
    SQLITE_URL: str = "sqlite:///./ecg_analysis.db"
    
    @validator("DATABASE_URL", pre=True)
    def assemble_db_connection(cls, v: Optional[str], values: dict) -> str:
        """Assemble database URL from components if not provided"""
        if isinstance(v, str) and v:
            return v
        
        # Try to build PostgreSQL URL from components
        try:
            return f"postgresql://{values.get('POSTGRES_USER')}:{values.get('POSTGRES_PASSWORD')}@{values.get('POSTGRES_SERVER')}:{values.get('POSTGRES_PORT')}/{values.get('POSTGRES_DB')}"
        except:
            # Fallback to SQLite for development
            return "sqlite:///./ecg_analysis.db"
    
    # CORS / host lockdown. Comma-separated env vars; "*" (the insecure default)
    # is only used when the var is unset, e.g. for local development.
    ALLOWED_ORIGINS: str = os.getenv("ALLOWED_ORIGINS", "*")
    ALLOWED_HOSTS: str = os.getenv("ALLOWED_HOSTS", "*")

    @property
    def BACKEND_CORS_ORIGINS(self) -> List[str]:
        return [o.strip() for o in self.ALLOWED_ORIGINS.split(",") if o.strip()]

    @property
    def TRUSTED_HOSTS(self) -> List[str]:
        return [h.strip() for h in self.ALLOWED_HOSTS.split(",") if h.strip()]

    # File Upload Settings
    MAX_FILE_SIZE: int = 10 * 1024 * 1024  # 10MB
    ALLOWED_FILE_EXTENSIONS: List[str] = [".jpg", ".jpeg", ".png", ".pdf"]
    UPLOAD_DIR: str = "ecg_images"
    REPORTS_DIR: str = "reports"

    # Cloudflare R2 (S3-compatible) object storage. When unset, the app falls
    # back to local disk storage (fine for local dev; NOT persistent on most
    # free hosting tiers, since their filesystems are ephemeral).
    R2_ACCOUNT_ID: Optional[str] = os.getenv("R2_ACCOUNT_ID")
    R2_ACCESS_KEY_ID: Optional[str] = os.getenv("R2_ACCESS_KEY_ID")
    R2_SECRET_ACCESS_KEY: Optional[str] = os.getenv("R2_SECRET_ACCESS_KEY")
    R2_BUCKET_NAME: Optional[str] = os.getenv("R2_BUCKET_NAME")
    R2_PUBLIC_URL: Optional[str] = os.getenv("R2_PUBLIC_URL")  # e.g. https://pub-xxxx.r2.dev

    @property
    def STORAGE_BACKEND(self) -> str:
        """'r2' when fully configured, otherwise 'local'."""
        if all([self.R2_ACCOUNT_ID, self.R2_ACCESS_KEY_ID, self.R2_SECRET_ACCESS_KEY, self.R2_BUCKET_NAME]):
            return "r2"
        return "local"

    # ML Model Settings
    MODEL_PATH: str = "models/heartbeat_model/model.tflite"
    MODEL_INPUT_SHAPE: tuple = (1, 187, 1)
    
    # Email Settings (for notifications)
    SMTP_TLS: bool = True
    SMTP_PORT: Optional[int] = None
    SMTP_HOST: Optional[str] = None
    SMTP_USER: Optional[str] = None
    SMTP_PASSWORD: Optional[str] = None
    EMAILS_FROM_EMAIL: Optional[str] = None
    EMAILS_FROM_NAME: Optional[str] = None
    
    # Admin Settings
    FIRST_SUPERUSER: str = "admin@ecganalysis.com"
    FIRST_SUPERUSER_PASSWORD: str = "admin123"
    
    # Logging
    LOG_LEVEL: str = "INFO"
    
    class Config:
        case_sensitive = True
        env_file = ".env"

# Global settings instance
settings = Settings()
