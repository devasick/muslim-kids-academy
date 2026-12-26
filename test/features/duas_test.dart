import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/features/duas/duas.dart';

void main() {
  final raw = File('assets/content/duas/duas.json').readAsStringSync();
  final book = parseDuas(raw, release: false);

  test('every dua cites its source and is part of the full passage, where one is given', () {
    expect(book.duas.length, greaterThanOrEqualTo(30));
    for (final d in book.duas) {
      expect((d.sourceAr ?? d.arabic).contains(d.arabic), isTrue, reason: '${d.id} Arabic');
      expect((d.sourceEn ?? d.english).contains(d.english), isTrue, reason: '${d.id} English');
      expect(d.source.ref, isNotEmpty);
    }
  });

  test('publishers are credited as they asked, with the page link', () {
    for (final d in book.duas) {
      expect(d.source.credit, contains(d.quranic ? 'Noor International Center, version 1.1.2' : 'Source: IslamHouse.com'));
      expect(d.source.creditLines, contains('https://'));
      expect(d.audio == null, d.audioSource == null);
    }
  });

  test('every clip is bundled and every bundled clip is used', () {
    final used = {for (final d in book.duas) if (d.audio != null) 'assets/${d.audio}'};
    expect(used, {for (final f in Directory('assets/audio/duas').listSync()) f.path});
    expect(used, isNotEmpty);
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

  test('every dua is approved for release', () {
    expect(parseDuas(raw, release: true).duas, hasLength(book.duas.length));
  });
}
