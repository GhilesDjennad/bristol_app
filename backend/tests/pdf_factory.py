"""Fabrique de petits PDF pour les tests."""

from fpdf import FPDF

# Assez long pour ne pas être pris pour une page scannée.
COURSE_TEXT = "La photosynthèse transforme l'énergie lumineuse en énergie chimique. "


def make_pdf(*pages: str, password: str | None = None) -> bytes:
    """Renvoie un PDF avec une page par texte donné."""
    pdf = FPDF()
    pdf.set_font("Helvetica", size=12)
    if password:
        pdf.set_encryption(owner_password="prof", user_password=password)
    for text in pages:
        pdf.add_page()
        pdf.multi_cell(0, text=text)
    return bytes(pdf.output())
