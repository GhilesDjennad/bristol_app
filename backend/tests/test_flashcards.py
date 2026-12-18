import pytest
from fastapi.testclient import TestClient

from app.generator import GenerationError
from app.main import app
from app.schemas import Flashcard
from app.upload import MAX_PDF_BYTES
from tests.pdf_factory import COURSE_TEXT, make_pdf

client = TestClient(app)

PDF = make_pdf(COURSE_TEXT)


@pytest.fixture(autouse=True)
def fake_generator(monkeypatch):
    """Aucun test n'appelle le vrai Groq : ni clé, ni quota, ni réseau."""

    def fake(pages, card_count, difficulty):
        return [Flashcard(question="Q ?", answer="R") for _ in range(card_count)]

    monkeypatch.setattr("app.main.generate_flashcards", fake)


def send(content=PDF, card_count=10, difficulty="Moyen"):
    """Envoie une demande valide, sauf ce que le test choisit de changer."""
    return client.post(
        "/flashcards",
        files={"file": ("cours.pdf", content)},
        data={"card_count": card_count, "difficulty": difficulty},
    )


@pytest.mark.parametrize("card_count", [5, 30])
def test_renvoie_le_nombre_de_cartes_demande(card_count):
    response = send(card_count=card_count)

    assert response.status_code == 200
    cards = response.json()["flashcards"]
    assert len(cards) == card_count
    # Exactement les champs que lit Flashcard.fromJson dans l'app.
    assert cards[0].keys() == {"question", "answer"}


@pytest.mark.parametrize("card_count", [4, 31])
def test_refuse_un_nombre_de_cartes_hors_limites(card_count):
    assert send(card_count=card_count).status_code == 422


def test_refuse_un_fichier_qui_n_est_pas_un_pdf():
    response = send(content=b"bonjour")

    assert response.status_code == 415
    assert response.json() == {"detail": "Ce fichier n'est pas un PDF."}


def test_refuse_un_pdf_trop_lourd():
    response = send(content=PDF + b"0" * MAX_PDF_BYTES)

    assert response.status_code == 413


def test_refuse_une_difficulte_inconnue():
    assert send(difficulty="Impossible").status_code == 422


def test_explique_pourquoi_un_pdf_est_illisible():
    response = send(content=make_pdf(COURSE_TEXT, password="secret"))

    assert response.status_code == 422
    assert response.json() == {"detail": "Ce PDF est protégé par un mot de passe."}


def test_transmet_l_echec_de_la_generation(monkeypatch):
    def fail(pages, card_count, difficulty):
        raise GenerationError("Réessayez dans une minute.")

    monkeypatch.setattr("app.main.generate_flashcards", fail)

    response = send()

    assert response.status_code == 503
    assert response.json() == {"detail": "Réessayez dans une minute."}
