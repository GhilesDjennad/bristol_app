"""Choix des pages à lire et du texte à envoyer quand le cours est long."""

from collections.abc import Sequence


def spread(items: Sequence, count: int) -> list:
    """Garde au plus count éléments, espacés régulièrement du début à la fin."""
    count = min(count, len(items))
    return [items[i * len(items) // count] for i in range(count)]


def select_text(pages: list[str], max_characters: int) -> str:
    """Garde des pages entières, réparties du début à la fin du cours."""
    # dict.fromkeys retire les doublons sans changer l'ordre : une diapositive
    # animée donne souvent plusieurs pages identiques.
    pages = list(dict.fromkeys(text.strip() for text in pages if text.strip()))

    # On essaie avec toutes les pages, puis de moins en moins, jusqu'à ce que
    # ça tienne.
    for count in range(len(pages), 0, -1):
        text = "\n\n".join(spread(pages, count))
        if len(text) <= max_characters:
            return text

    # Même une seule page est trop longue : on garde son début.
    return pages[0][:max_characters]
