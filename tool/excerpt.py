"""Shared helper: copy an excerpt from a source text, failing if it is not word-for-word."""
import sys
import unicodedata


def need(sub, full, where):
    """Return the source's own slice matching `sub` (compared after Unicode canonical
    ordering of diacritics, so mark order typed here never changes the source text)."""
    key = unicodedata.normalize('NFD', sub)
    for i in range(len(full)):
        for j in range(i + 1, min(len(full), i + 2 * len(sub)) + 1):
            if unicodedata.normalize('NFD', full[i:j]) == key:
                return full[i:j]
    sys.exit(f'NOT A SUBSTRING ({where}): {sub!r}')


def previous_reviews(dest, list_key, id_key):
    """Reviewer decisions already recorded in the shipped file, so rebuilding never resets them."""
    import json as _json
    if not dest.exists():
        return {}
    return {str(x[id_key]): x['review'] for x in _json.loads(dest.read_text())[list_key] if 'review' in x}
