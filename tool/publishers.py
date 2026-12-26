"""The two publishers' texts, and the attribution lines they asked us to show."""
import json
import pathlib
import re
import sys

HISN = dict(type='hisn', title='Fortress of the Muslim (Hisn al-Muslim)',
            credit='Said bin Ali bin Wahf Al-Qahtani. Source: IslamHouse.com', url='https://islamhouse.com/en/books/39062/')
HISN_AUDIO = dict(type='audio', title='حصن المسلم من أذكار الكتاب والسنة',
                  credit='Hisn al-Muslim, read by Sulayman al-Shuwayhi. Source: IslamHouse.com',
                  url='https://islamhouse.com/ar/audios/2799103/')
# Check https://quranenc.com/api/v1/translations/list/en for a newer version before each release.
SAHEEH_VERSION = '1.1.2'
SAHEEH = dict(credit=f'Noor International Center, version {SAHEEH_VERSION}. Source: QuranEnc.com',
              url='https://quranenc.com/en/browse/english_saheeh')


def verse(folder, ref):
    s, v = ref.split(':')
    return next(x for x in json.loads((pathlib.Path(folder) / f'q{s}.json').read_text())['result'] if x['aya'] == v)


def footnotes(x, text):
    """The footnotes whose [number] appears in `text` (all of them, for a whole verse)."""
    notes = re.split(r'\n(?=\[\d+\])', x['footnotes'] or '')
    return '\n'.join(n for n in notes if n and n[:n.index(']') + 1] in text)


class Book:
    """The Hisn al-Muslim PDF, read so that wrapped lines and footnote marks don't matter."""

    def __init__(self, path):
        import fitz
        self.doc = fitz.open(path)

    @staticmethod
    def _squash(t):
        # The PDF draws the ﷺ sign with a private-use glyph.
        t = re.sub(r'\(\s*\)|\(ﷺ\)', '', t.replace('\uf067', ''))
        t = re.sub(r'\(\d+\)', '', t)
        return re.sub(r'[\s“”‘’"]+', '', t).lower()

    def check(self, text, pages, where):
        a, _, b = pages.partition('-')
        got = ''
        for n in range(int(a), int(b or a) + 1):
            lines = [l for bl in self.doc[n - 1].get_text('dict')['blocks'] for l in bl.get('lines', [])
                     if max(s['size'] for s in l['spans']) > 11.5 and l['bbox'][1] > 40]
            got += ' '.join(''.join(s['text'] for s in l['spans'] if 'KFGQPC' not in s['font']) for l in lines) + ' '
        if self._squash(text) not in self._squash(got):
            sys.exit(f'NOT IN THE BOOK ({where}, PDF page {pages}): {text}\n\nPage text: {got}')
