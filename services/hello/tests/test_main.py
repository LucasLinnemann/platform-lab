from fastapi.testclient import TestClient

from hello.config import settings
from hello.main import app

client = TestClient(app)

client = TestClient(app)


def test_healthz() -> None:
    response = client.get("/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["service"] == "hello"
    assert response.json()["message"] == "hello from platform-lab"


def test_metrics() -> None:
    response = client.get("/metrics")
    assert response.status_code == 200
    assert "http_request_duration_seconds" in response.text


def test_root_faults_when_rate_is_one(monkeypatch) -> None:
    monkeypatch.setattr(settings, "fault_rate", 1.0)
    response = client.get("/")
    assert response.status_code == 500
