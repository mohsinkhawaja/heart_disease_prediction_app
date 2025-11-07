from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_predict_requires_auth():
    resp = client.post('/api/ecg/predict', json={'model': 'ecg_image', 'data': [0,1,2]})
    # Should be unauthorized (401) because no token provided
    assert resp.status_code in (401, 403)
