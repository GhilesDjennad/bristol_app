import json
from unittest.mock import Mock

import pytest

from app.generator import generate_flashcards
from app.schemas import Difficulty
from app.settings import Settings


@pytest.fixture
def create(monkeypatch):
    """Remplace Groq par un faux, qui renvoie toujours les mêmes 7 cartes."""
    cards = [{"question": "Qu'y a\u2011t\u2011il ?", "answer": "Rien."}] * 7
    create = Mock()
    create.return_value.choices = [
        Mock(message=Mock(content=json.dumps({"flashcards": cards})))
    ]
    create.return_value.usage = Mock(prompt_tokens=100, completion_tokens=50)

    client = Mock()
    client.chat.completions.create = create
    monkeypatch.setattr("app.generator.Groq", lambda api_key: client)
    monkeypatch.setattr(
        "app.generator.get_settings", lambda: Settings(groq_api_key="cle-de-test")
    )
    return create


def test_envoie_le_cours_et_les_reglages(create):
    generate_flashcards(["La photosynthèse"], 5, Difficulty.HARD)

    message = create.call_args.kwargs["messages"][1]["content"]
    assert "exactement 5 cartes" in message
    assert "Difficile" in message
    assert "La photosynthèse" in message


def test_ne_renvoie_jamais_plus_de_cartes_que_demande(create):
    assert len(generate_flashcards(["Cours"], 5, Difficulty.EASY)) == 5


def test_remplace_les_caracteres_absents_des_polices_de_l_app(create):
    cards = generate_flashcards(["Cours"], 5, Difficulty.EASY)

    assert cards[0].question == "Qu'y a-t-il ?"
