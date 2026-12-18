"""Affiche le texte que le serveur lira dans un PDF.

Depuis backend/ : python -m scripts.read_pdf cours.pdf
"""

import sys
from pathlib import Path

from app.pdf import extract_pages

pages = extract_pages(Path(sys.argv[1]).read_bytes())

print(f"{len(pages)} pages, {sum(len(text) for text in pages)} caractères")
for number, text in enumerate(pages[:3], start=1):
    print(f"\n--- Page {number} ---")
    print(text)
