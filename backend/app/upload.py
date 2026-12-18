"""Vérification du fichier envoyé par l'app."""

from fastapi import HTTPException, UploadFile, status

MAX_PDF_MEGABYTES = 20
MAX_PDF_BYTES = MAX_PDF_MEGABYTES * 1024 * 1024


def read_pdf(file: UploadFile) -> bytes:
    """Renvoie le contenu du PDF, ou refuse la demande avec un message clair."""
    # Un octet de plus que la limite suffit pour savoir si elle est dépassée,
    # sans charger tout un fichier énorme en mémoire.
    content = file.file.read(MAX_PDF_BYTES + 1)
    if len(content) > MAX_PDF_BYTES:
        raise HTTPException(
            status.HTTP_413_CONTENT_TOO_LARGE,
            f"Ce PDF est trop lourd ({MAX_PDF_MEGABYTES} Mo maximum).",
        )

    # Un vrai PDF commence par « %PDF- ». On ne se fie pas au nom du fichier :
    # n'importe quoi peut s'appeler cours.pdf.
    if b"%PDF-" not in content[:1024]:
        raise HTTPException(
            status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            "Ce fichier n'est pas un PDF.",
        )

    return content
