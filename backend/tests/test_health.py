from fastapi.testclient import TestClient

from app.main import app

# Appelle l'API en mémoire : pas besoin de lancer le serveur.
client = TestClient(app)


def test_health_repond_ok():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
