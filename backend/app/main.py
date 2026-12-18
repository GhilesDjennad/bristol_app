"""Point d'entrée de l'API Bristol."""

from typing import Annotated

from fastapi import FastAPI, Form, HTTPException, UploadFile, status

from app.pdf import UnreadablePdfError, extract_pages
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
    try:
        pages = extract_pages(read_pdf(file))
    except UnreadablePdfError as error:
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, str(error)
        ) from error

    return FlashcardsResponse(
        flashcards=[
            Flashcard(
                question=f"Question {i} ({difficulty})",
                answer=f"{len(pages)} pages, {len(''.join(pages))} caractères lus",
            )
            for i in range(1, card_count + 1)
        ]
    )
