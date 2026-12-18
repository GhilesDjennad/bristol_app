"""Point d'entrée de l'API Bristol."""

from typing import Annotated

from fastapi import FastAPI, Form, UploadFile

from app.schemas import Difficulty, Flashcard, FlashcardsResponse
from app.upload import read_pdf

app = FastAPI(title="Bristol API")


@app.get("/health")
def health() -> dict[str, str]:
    """Dit seulement que le serveur tourne."""
    return {"status": "ok"}


@app.post("/flashcards")
def create_flashcards(
    file: UploadFile,
    card_count: Annotated[int, Form(ge=5, le=30)],
    difficulty: Annotated[Difficulty, Form()],
) -> FlashcardsResponse:
    """Renvoie de fausses cartes, en attendant Groq."""
    pdf = read_pdf(file)

    return FlashcardsResponse(
        flashcards=[
            Flashcard(
                question=f"Question {i} ({difficulty})",
                answer=f"PDF reçu : {len(pdf)} octets",
            )
            for i in range(1, card_count + 1)
        ]
    )
