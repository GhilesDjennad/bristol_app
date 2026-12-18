"""Point d'entrée de l'API Bristol."""

from typing import Annotated

from fastapi import FastAPI, Form, HTTPException, UploadFile, status

from app.generator import GenerationError, generate_flashcards
from app.pdf import UnreadablePdfError, extract_pages
from app.schemas import Difficulty, FlashcardsResponse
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
    """Crée des flashcards à partir d'un cours en PDF."""
    try:
        pages = extract_pages(read_pdf(file))
    except UnreadablePdfError as error:
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, str(error)
        ) from error

    try:
        flashcards = generate_flashcards(pages, card_count, difficulty)
    except GenerationError as error:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, str(error)) from error

    return FlashcardsResponse(flashcards=flashcards)
