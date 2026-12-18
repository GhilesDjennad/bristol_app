import pytest

from app.pdf import UnreadablePdfError, extract_pages
from tests.pdf_factory import COURSE_TEXT, make_pdf


def test_renvoie_le_texte_de_chaque_page_dans_l_ordre():
    pages = extract_pages(make_pdf(f"Un. {COURSE_TEXT}", f"Deux. {COURSE_TEXT}"))

    assert len(pages) == 2
    assert pages[0].startswith("Un.")
    assert pages[1].startswith("Deux.")
    # Les accents doivent survivre à la lecture.
    assert "énergie" in pages[0]


def test_refuse_un_pdf_protege():
    with pytest.raises(UnreadablePdfError, match="mot de passe"):
        extract_pages(make_pdf(COURSE_TEXT, password="secret"))


def test_refuse_un_pdf_abime():
    with pytest.raises(UnreadablePdfError, match="abîmé"):
        extract_pages(b"%PDF-1.7\n")


def test_refuse_un_scan():
    # Comme un vrai scan : trois pages, avec seulement une signature.
    pages = ["Scanné par une application"] * 3

    with pytest.raises(UnreadablePdfError, match="scan"):
        extract_pages(make_pdf(*pages))
