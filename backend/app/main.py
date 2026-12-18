"""Point d'entrée de l'API Bristol."""

from fastapi import FastAPI

app = FastAPI(title="Bristol API")


@app.get("/health")
def health() -> dict[str, str]:
    """Dit seulement que le serveur tourne."""
    return {"status": "ok"}
