import pytest

from app import app


@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as test_client:
        yield test_client


def test_home(client):
    response = client.get("/")
    assert response.status_code == 200
    assert b"Welcome" in response.data or b"Python" in response.data


def test_about(client):
    response = client.get("/about")
    assert response.status_code == 200


def test_not_found(client):
    response = client.get("/nonexistent")
    assert response.status_code == 404
