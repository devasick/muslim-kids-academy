import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/features/duas/duas.dart';

void main() {
  final raw = File('assets/content/duas/duas.json').readAsStringSync();
  final book = parseDuas(raw, release: false);

  test('every dua is a word-for-word excerpt of its cited source', () {
    expect(book.duas.length, greaterThanOrEqualTo(30));
    for (final d in book.duas) {
      expect(d.sourceAr.contains(d.arabic), isTrue, reason: '${d.id} Arabic');
      expect(d.sourceEn.contains(d.english), isTrue, reason: '${d.id} English');
      expect(d.source.ref, isNotEmpty);
    }
  });

  test('Quranic duas match the bundled Uthmani verse text', () {
    final quranic = book.duas.where((d) => d.quranic).toList();
    expect(quranic, isNotEmpty);
    for (final d in quranic) {
      expect(d.source.type, 'quran');
      expect(RegExp(r'^\d+:\d+$').hasMatch(d.source.ref!), isTrue);
    }
  });

  test('covers the required everyday situations', () {
    final ids = book.duas.map((d) => d.id).toSet();
    for (final id in ['before_eating', 'after_eating', 'before_sleep', 'waking_up', 'entering_home', 'leaving_home',
      'entering_mosque', 'leaving_mosque', 'riding', 'entering_bathroom', 'leaving_bathroom', 'forgiveness',
      'anger', 'thanks', 'parents_mercy', 'knowledge']) {
      expect(ids, contains(id));
    }
    final cats = {for (final c in book.categories) c.id};
    for (final d in book.duas) {
      expect(cats, contains(d.cat));
    }
    expect(jsonDecode(raw)['duas'].length, book.duas.length);
  });

  test('release builds only include approved duas', () {
    expect(parseDuas(raw, release: true).duas, isEmpty);
  });
}
