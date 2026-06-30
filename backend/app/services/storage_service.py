"""
Storage abstraction used by every upload/download endpoint (ECG images, PDF
reports, doctor credential documents, profile pictures).

Writes to Cloudflare R2 (S3-compatible) when R2_* env vars are configured;
otherwise falls back to local disk using the same relative-path convention
the app already used before this module existed (e.g. "ecg_images/3_x.jpg").

Most free app-hosting tiers (e.g. Render's free web service) wipe local disk
on every restart/redeploy, so R2 is what makes uploads actually persist in
production. Local disk remains the default for local development.
"""
import os
import shutil
from typing import BinaryIO, Optional

from app.core.config import settings


class StorageService:
    def __init__(self):
        self.backend = settings.STORAGE_BACKEND
        self._client = None
        self._bucket = None
        if self.backend == "r2":
            import boto3
            self._client = boto3.client(
                "s3",
                endpoint_url=f"https://{settings.R2_ACCOUNT_ID}.r2.cloudflarestorage.com",
                aws_access_key_id=settings.R2_ACCESS_KEY_ID,
                aws_secret_access_key=settings.R2_SECRET_ACCESS_KEY,
                region_name="auto",
            )
            self._bucket = settings.R2_BUCKET_NAME

    def save(self, file_obj: BinaryIO, key: str) -> str:
        """Save a file-like object under `key` (a relative path, e.g. 'ecg_images/3_x.jpg').
        Returns the key unchanged, for storing on the DB record."""
        if self.backend == "r2":
            file_obj.seek(0)
            self._client.upload_fileobj(file_obj, self._bucket, key)
        else:
            os.makedirs(os.path.dirname(key) or ".", exist_ok=True)
            with open(key, "wb") as f:
                shutil.copyfileobj(file_obj, f)
        return key

    def save_bytes(self, data: bytes, key: str) -> str:
        if self.backend == "r2":
            self._client.put_object(Bucket=self._bucket, Key=key, Body=data)
        else:
            os.makedirs(os.path.dirname(key) or ".", exist_ok=True)
            with open(key, "wb") as f:
                f.write(data)
        return key

    def read(self, key: str) -> bytes:
        if self.backend == "r2":
            response = self._client.get_object(Bucket=self._bucket, Key=key)
            return response["Body"].read()
        with open(key, "rb") as f:
            return f.read()

    def exists(self, key: str) -> bool:
        if self.backend == "r2":
            from botocore.exceptions import ClientError
            try:
                self._client.head_object(Bucket=self._bucket, Key=key)
                return True
            except ClientError:
                return False
        return os.path.exists(key)

    def delete(self, key: str) -> None:
        if self.backend == "r2":
            self._client.delete_object(Bucket=self._bucket, Key=key)
        elif os.path.exists(key):
            os.remove(key)

    def public_url(self, key: Optional[str]) -> Optional[str]:
        """Public URL for a key, only meaningful for objects intended to be
        publicly readable (e.g. avatars). Returns None when not available so
        callers can fall back to an authenticated proxy-download route."""
        if not key:
            return None
        if self.backend == "r2" and settings.R2_PUBLIC_URL:
            return f"{settings.R2_PUBLIC_URL.rstrip('/')}/{key}"
        return None


_storage_instance: Optional[StorageService] = None


def get_storage() -> StorageService:
    global _storage_instance
    if _storage_instance is None:
        _storage_instance = StorageService()
    return _storage_instance
