import os
import json
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_google_auth_missing_token():
    resp = client.post('/api/auth/google', json={'id_token': ''})
    assert resp.status_code == 400
    assert resp.json()['detail'] == 'Missing id_token'
