"""Génère de vraies cartes à partir d'un PDF, sans passer par l'API.

Depuis backend/ : python -m scripts.generate cours.pdf 5 Moyen
"""

import logging
import sys
from pathlib import Path

from app.generator import generate_flashcards
from app.pdf import extract_pages
from app.schemas import Difficulty

# Affiche aussi le nombre de tokens consommés.
logging.basicConfig(level=logging.INFO, format="%(message)s")

path, card_count, difficulty = sys.argv[1:]
pages = extract_pages(Path(path).read_bytes())
cards = generate_flashcards(pages, int(card_count), Difficulty(difficulty))

for number, card in enumerate(cards, start=1):
    print(f"\n{number}. {card.question}")
    print(f"   {card.answer}")
