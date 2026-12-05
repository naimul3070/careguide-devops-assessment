from fastapi.testclient import TestClient

from app.config import settings
from app.main import app


def test_root_endpoint():
    with TestClient(app) as client:
        response = client.get("/")

    assert response.status_code == 200
    assert response.json() == {
        "message": "Hello from DevOps Task!",
        "status": "running",
        "version": settings.version,
    }


def test_health_endpoint():
    with TestClient(app) as client:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_unknown_endpoint():
    with TestClient(app) as client:
        response = client.get("/does-not-exist")

    assert response.status_code == 404


def test_metrics_endpoint():
    with TestClient(app) as client:
        response = client.get("/metrics")

    assert response.status_code == 200
    assert "careguide_http_requests_total" in response.text
    assert "careguide_http_errors_total" in response.text
    assert "careguide_http_request_duration_seconds" in response.text


def test_request_counter_increments():
    with TestClient(app) as client:
        client.get("/")
        metrics_response = client.get("/metrics")

    assert metrics_response.status_code == 200
    assert 'path="/",status="200"' in metrics_response.text
