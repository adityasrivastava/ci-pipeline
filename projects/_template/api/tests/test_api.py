from fastapi.testclient import TestClient
from app import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_list_items():
    response = client.get("/api/items")
    assert response.status_code == 200
    assert len(response.json()["items"]) >= 1
