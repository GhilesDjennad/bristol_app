from app.selection import select_text


def test_garde_tout_un_cours_court():
    assert select_text(["Un", "Deux", "Trois"], 100) == "Un\n\nDeux\n\nTrois"


def test_prend_des_pages_dans_tout_un_cours_long():
    pages = [f"Page {number} " + "x" * 1000 for number in range(1, 61)]

    text = select_text(pages, 10_000)

    assert len(text) <= 10_000
    assert "Page 1 " in text
    # Au moins une page du dernier quart, pas seulement le début.
    assert any(f"Page {number} " in text for number in range(46, 61))


def test_retire_les_pages_vides_ou_en_double():
    assert select_text(["Un", "Un", "  ", "Deux"], 100) == "Un\n\nDeux"


def test_coupe_une_page_trop_longue():
    assert select_text(["x" * 500], 100) == "x" * 100
