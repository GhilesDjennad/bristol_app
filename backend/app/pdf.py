"""Lecture du texte d'un PDF."""

import logging
from io import BytesIO

from pypdf import PdfReader
from pypdf.errors import FileNotDecryptedError

from app.selection import spread

logger = logging.getLogger(__name__)

# En dessous, ce sont sans doute des pages scannées : des images, avec au mieux
# un numéro de page ou la signature de l'application de scan.
MIN_CHARACTERS_PER_PAGE = 50

# Lire une page prend du temps, et Groq n'en recevra que quelques-unes : inutile
# de toutes les lire dans un polycopié de 500 pages.
MAX_PAGES = 60


class UnreadablePdfError(Exception):
    """Un vrai PDF, mais dont on ne peut pas tirer de texte."""


def extract_pages(content: bytes) -> list[str]:
    """Renvoie le texte des pages, dans l'ordre (60 au plus, bien réparties)."""
    try:
        reader = PdfReader(BytesIO(content))
        pages = [page.extract_text() for page in spread(reader.pages, MAX_PAGES)]
    except FileNotDecryptedError as error:
        raise UnreadablePdfError("Ce PDF est protégé par un mot de passe.") from error
    except Exception as error:
        # Un PDF abîmé peut provoquer presque n'importe quelle erreur dans
        # pypdf : on garde le détail dans les logs, pas dans la réponse.
        logger.warning("Lecture du PDF impossible : %r", error)
        raise UnreadablePdfError("Ce PDF est abîmé, impossible de le lire.") from error

    characters = sum(len(text.strip()) for text in pages)
    if not pages or characters < MIN_CHARACTERS_PER_PAGE * len(pages):
        raise UnreadablePdfError(
            "Ce PDF ne contient presque pas de texte. C'est peut-être un scan."
        )

    return pages
