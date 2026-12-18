"""Forme des données échangées avec l'app Flutter."""

from enum import StrEnum

from pydantic import BaseModel, Field


class Difficulty(StrEnum):
    """Les trois choix de l'écran d'import, écrits exactement pareil."""

    EASY = "Facile"
    MEDIUM = "Moyen"
    HARD = "Difficile"


class Flashcard(BaseModel):
    """Une carte : les mêmes champs que la classe Flashcard de l'app."""

    question: str
    answer: str


class FlashcardsResponse(BaseModel):
    """Ce que l'API renvoie quand la génération a réussi."""

    # Jamais de liste vide : elle ferait planter l'écran de révision.
    flashcards: list[Flashcard] = Field(min_length=1)
