import os
from cryptography.fernet import Fernet

_key_env = 'APP_DATA_ENC_KEY'
_key = os.environ.get(_key_env)
if not _key:
    # Generate ephemeral key (log warning). In production this must be persistent + rotated.
    _key = Fernet.generate_key().decode()
    os.environ[_key_env] = _key
fernet = Fernet(_key.encode())

def encrypt_text(value: str) -> str:
    if value is None:
        return value
    return fernet.encrypt(value.encode()).decode()

def decrypt_text(value: str) -> str:
    if value is None:
        return value
    try:
        return fernet.decrypt(value.encode()).decode()
    except Exception:
        return value  # fallback if already plaintext
