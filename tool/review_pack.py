"""Export all draft content to one reviewer spreadsheet, and import the decisions back.

  python3 tool/review_pack.py export review/content_review.xlsx
  python3 tool/review_pack.py import review/content_review.xlsx   # after the reviewer fills it in

Each sheet is one section. Only rows marked "Approved" with no correction become visible in
the Play Store build; everything else stays hidden until fixed and re-reviewed.
"""
import datetime
import json
import sys

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

DECISIONS = ['Approved', 'Needs change', 'Remove']
REVIEW_COLS = ['Decision', 'Corrections (write the correct text)', 'Reviewer notes']


def _lines(items):
    return '\n'.join(i for i in items if i)


def _lesson_rows(data, stories):
    for l in data['lessons']:
        if (l['module'] == 'stories') != stories:
            continue
        pages_en = _lines(f"{k + 1}. {p['title']['en']}: {p['body']['en']}" for k, p in enumerate(l['pages']))
        pages_ar = _lines(f"{k + 1}. {p['title']['ar']}: {p['body']['ar']}" for k, p in enumerate(l['pages']))
        quotes = _lines(f"[{p['quote']['ref']}] {p['quote']['ar']} — {p['quote']['en']}" for p in l['pages'] if 'quote' in p)
        quiz_en = _lines(f"Q: {q['q']['en']}  ✔ {q['options'][q['answer']]['en']}  ✘ " +
                         ' / '.join(o['en'] for k, o in enumerate(q['options']) if k != q['answer']) for q in l['quiz'])
        quiz_ar = _lines(f"س: {q['q']['ar']}  ✔ {q['options'][q['answer']]['ar']}" for q in l['quiz'])
        yield [l['id'], l['module'], l['title']['en'], l['title']['ar'], pages_en, pages_ar, quotes, quiz_en, quiz_ar]


# sheet name, file, list key, id key, columns, row builder, column widths, Arabic column indexes
SECTIONS = [
    ('Arabic letters', 'assets/content/arabic/letters.json', 'letters', 'id',
     ['ID', 'Letter', 'Name (Arabic)', 'Name (transliteration)', 'Example word', 'Word transliteration', 'Meaning', 'Picture'],
     lambda d: ([l['id'], l['letter'], l['name_ar'], l['name_translit'], e['word'], e['translit'], e['meaning_en'],
                 e.get('emoji') or ''] for l in d['letters'] for e in l['examples'][:1]),
     [12, 8, 14, 14, 14, 16, 16, 8], (1, 2, 4)),
    ('Duas', 'assets/content/duas/duas.json', 'duas', 'id',
     ['ID', 'Title (English)', 'Title (Arabic)', 'Dua shown to children (Arabic)', 'Transliteration', 'English meaning',
      'When to say it (English)', 'When to say it (Arabic)', 'Repeat', 'Source', 'Full source text (Arabic)'],
     lambda d: ([x['id'], x['title_en'], x['title_ar'], x['arabic'], x['translit'], x['english'], x['when_en'], x['when_ar'],
                 x['count'], f"{x['source']['title']} {x['source']['ref']}", x.get('source_text', x)['ar' if 'source_text' in x else 'arabic']] for x in d['duas']),
     [16, 20, 18, 40, 30, 36, 30, 26, 7, 30, 50], (2, 3, 7, 10)),
    ('Quran', 'assets/content/quran/surahs.json', 'surahs', 'number',
     ['Surah', 'Name', 'Name (Arabic)', 'Verses (Arabic, Uthmani)', 'English meaning (Saheeh International)', 'Transliteration'],
     lambda d: ([s['number'], f"{s['name_translit']} ({s['name_en']})", s['name_ar'],
                 _lines(f"{v['text']} ({v['n']})" for v in s['verses']),
                 _lines(f"{v['n']}. {v['translation']}" for v in s['verses']),
                 _lines(f"{v['n']}. {v['translit']}" for v in s['verses'])] for s in d['surahs']),
     [8, 26, 14, 60, 60, 50], (2, 3)),
    ('Names of Allah', 'assets/content/names/names.json', 'names', 'n',
     ['No.', 'Name (Arabic)', 'Transliteration', 'English meaning', 'Quran references (auto-checked)'],
     lambda d: ([n['n'], n['name'], n['translit'], n['meaning_en'], ', '.join(n['quran_refs'])] for n in d['names']),
     [6, 18, 18, 30, 30], (1,)),
    ('Lessons', 'assets/content/lessons/lessons.json', 'lessons', 'id',
     ['ID', 'Section', 'Title (English)', 'Title (Arabic)', 'Pages (English)', 'Pages (Arabic)',
      'Quotes (copied from source)', 'Quiz (English)', 'Quiz (Arabic)'],
     lambda d: _lesson_rows(d, stories=False), [16, 10, 24, 24, 70, 70, 50, 60, 50], (3, 5, 8)),
    ('Stories', 'assets/content/lessons/lessons.json', 'lessons', 'id',
     ['ID', 'Section', 'Title (English)', 'Title (Arabic)', 'Pages (English)', 'Pages (Arabic)',
      'Quotes', 'Quiz (English)', 'Quiz (Arabic)'],
     lambda d: _lesson_rows(d, stories=True), [16, 10, 24, 24, 70, 70, 10, 60, 50], (3, 5, 8)),
]

GUIDE = [
    'Muslim Kids Academy – content review',
    '',
    'Thank you for reviewing. This is a free, ad-free, offline app for Muslim children aged 4–12.',
    'Nothing reaches children in the Play Store version until you approve it.',
    '',
    'Each tab is one part of the app: Arabic letters, Duas, Quran, Names of Allah, Lessons, Stories.',
    'For every row:',
    '1. Read the content (English and Arabic).',
    '2. In "Decision" choose: Approved / Needs change / Remove.',
    '3. If something is wrong, write the correct text in "Corrections". Rows with corrections stay hidden until fixed.',
    '4. Add any other comments in "Reviewer notes".',
    '5. Fill in your name and the date below, then return this file.',
    '',
    'Where the text comes from:',
    '• Duas: Arabic, English and transliteration as published in Fortress of the Muslim (Hisn al-Muslim), IslamHouse.com; Quranic duas from the Quran.',
    '  Titles and "when to say it" were written by the app team.',
    '• Quran: Uthmani text (King Fahd Complex) with the Saheeh International English meaning (Noor International Center, version 1.1.2, QuranEnc.com).',
    '• Names of Allah: a public list; the Quran references were checked automatically against the Quran text.',
    '• Lessons and stories: written by the app team in simple words for children. Quotes inside them are copied from the Quran or Hisn al-Muslim.',
    '  Stories are made up and say so in the app. They contain no prophets or real people.',
    '',
    'Reviewer name:', 'Role / qualification:', 'Date:',
]
NAME_ROW = GUIDE.index('Reviewer name:') + 1


def export(path):
    wb = Workbook()
    guide = wb.active
    guide.title = 'How to review'
    for i, t in enumerate(GUIDE, 1):
        guide.cell(row=i, column=1, value=t)
    guide['A1'].font = Font(bold=True, size=14)
    guide.column_dimensions['A'].width = 120
    guide.column_dimensions['B'].width = 40
    for r in range(NAME_ROW, NAME_ROW + 3):
        guide.cell(row=r, column=1).font = Font(bold=True)
        guide.cell(row=r, column=2).fill = PatternFill('solid', fgColor='FFF3CD')
    total = 0
    for name, file, _, _, cols, rows, widths, arabic_cols in SECTIONS:
        ws = wb.create_sheet(name)
        ws.append(cols + REVIEW_COLS)
        for c in ws[1]:
            c.font = Font(bold=True, color='FFFFFF')
            c.fill = PatternFill('solid', fgColor='16866D')
            c.alignment = Alignment(wrap_text=True, vertical='center')
        for r in rows(json.load(open(file, encoding='utf-8'))):
            ws.append(list(r) + ['', '', ''])
        n = len(cols)
        dv = DataValidation(type='list', formula1='"%s"' % ','.join(DECISIONS), allow_blank=True)
        ws.add_data_validation(dv)
        dv.add(f'{get_column_letter(n + 1)}2:{get_column_letter(n + 1)}{max(ws.max_row, 2)}')
        for i, w in enumerate(widths + [16, 40, 36]):
            ws.column_dimensions[get_column_letter(i + 1)].width = w
        for row in ws.iter_rows(min_row=2):
            for cell in row:
                cell.alignment = Alignment(wrap_text=True, vertical='top')
            for idx in arabic_cols:
                row[idx].font = Font(name='Arial', size=16)
            for idx in range(n, n + 3):
                row[idx].fill = PatternFill('solid', fgColor='FFF3CD')
        ws.freeze_panes = 'B2'
        total += ws.max_row - 1
    wb.save(path)
    print('wrote', path, total, 'rows')


def import_(path):
    wb = load_workbook(path)
    g = wb['How to review']
    reviewer = ' – '.join(str(x) for x in (g.cell(NAME_ROW, 2).value, g.cell(NAME_ROW + 1, 2).value) if x) or None
    date = str(g.cell(NAME_ROW + 2, 2).value or datetime.date.today())
    files = {}
    for name, file, list_key, id_key, cols, *_ in SECTIONS:
        if name not in wb.sheetnames:
            continue
        data = files.setdefault(file, json.load(open(file, encoding='utf-8')))
        n = len(cols)
        rows = {str(r[0]): r for r in wb[name].iter_rows(min_row=2, values_only=True) if r[0] is not None}
        summary = {d: 0 for d in DECISIONS + ['(blank)']}
        for item in data[list_key]:
            r = rows.get(str(item[id_key]))
            if r is None:
                continue
            decision = (r[n] or '').strip()
            summary[decision if decision in DECISIONS else '(blank)'] += 1
            correction, notes = r[n + 1], r[n + 2]
            text = '; '.join(str(x) for x in (correction, notes) if x) or None
            if decision == 'Approved' and not correction:
                item['review'] = {'status': 'approved', 'reviewer': reviewer, 'date': date, 'notes': text}
            elif decision:
                # Corrections are applied by hand and re-reviewed; until then the item stays hidden.
                item['review'] = {'status': 'inReview', 'reviewer': reviewer, 'date': date,
                                  'notes': f'{decision}: {text}' if text else decision}
        print(f'{name}: {summary}')
    for file, data in files.items():
        with open(file, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=1)
            f.write('\n')


if __name__ == '__main__':
    {'export': export, 'import': import_}[sys.argv[1]](sys.argv[2])
