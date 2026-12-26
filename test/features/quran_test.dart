import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/features/quran/quran.dart';

void main() {
  final raw = File('assets/content/quran/surahs.json').readAsStringSync();

  test('ten short surahs with the standard verse counts', () {
    final b = parseQuran(raw, release: false);
    expect({for (final s in b.surahs) s.number: s.verses.length},
        {1: 7, 103: 3, 106: 4, 107: 7, 108: 3, 109: 6, 110: 3, 112: 4, 113: 5, 114: 6});
    for (final s in b.surahs) {
      expect([for (final v in s.verses) v.n], List.generate(s.verses.length, (i) => i + 1));
    }
    // Al-Fatihah verse 1 is the basmalah; the header uses the same text.
    expect(b.byNumber(1)!.verses.first.text, b.bismillah.text);
    expect(b.byNumber(1)!.bismillahHeader, isFalse);
    expect(b.byNumber(112)!.bismillahHeader, isTrue);
  });

  test('translation names its publisher and version, and every footnote number has its note', () {
    final b = parseQuran(raw, release: false);
    expect(b.translationSource!.credit, 'Noor International Center, version 1.1.2. Source: QuranEnc.com');
    for (final v in [b.bismillah, for (final s in b.surahs) ...s.verses]) {
      for (final m in RegExp(r'\[\d+\]').allMatches(v.translation)) {
        expect(v.notes, contains(m[0]!));
      }
    }
  });

  test('every surah is approved for release', () => expect(parseQuran(raw, release: true).surahs, hasLength(10)));

  test('arabicDigits', () => expect(arabicDigits(114), '١١٤'));
}
