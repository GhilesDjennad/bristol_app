"""Choix du texte à envoyer quand le cours est trop long."""


def select_text(pages: list[str], max_characters: int) -> str:
    """Garde des pages entières, réparties du début à la fin du cours."""
    # dict.fromkeys retire les doublons sans changer l'ordre : une diapositive
    # animée donne souvent plusieurs pages identiques.
    pages = list(dict.fromkeys(text.strip() for text in pages if text.strip()))

    # On essaie avec toutes les pages, puis de moins en moins, jusqu'à ce que
    # ça tienne. Elles restent toujours espacées régulièrement.
    for count in range(len(pages), 0, -1):
        chosen = [pages[i * len(pages) // count] for i in range(count)]
        text = "\n\n".join(chosen)
        if len(text) <= max_characters:
            return text

    # Même une seule page est trop longue : on garde son début.
    return pages[0][:max_characters]
