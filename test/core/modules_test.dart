import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/core/catalog/modules.dart';
import 'package:muslim_kids_academy/core/content/provenance.dart';
import 'package:muslim_kids_academy/features/arabic/letters.dart';
import 'package:muslim_kids_academy/features/duas/duas.dart';
import 'package:muslim_kids_academy/features/lessons/lessons.dart';
import 'package:muslim_kids_academy/features/names/names.dart';
import 'package:muslim_kids_academy/features/quran/quran.dart';

void main() {
  test('all 12 home categories exist with unique ids', () {
    expect(kModules, hasLength(12));
    expect(kModules.map((m) => m.id).toSet(), hasLength(12));
  });

  test('daily module is stable within a day and rotates across days', () {
    final morning = DateTime(2026, 11, 27, 7);
    final night = DateTime(2026, 11, 27, 23);
    expect(dailyModule(morning).id, dailyModule(night).id);
    final week = {for (var d = 0; d < 12; d++) dailyModule(morning.add(Duration(days: d))).id};
    expect(week, hasLength(12));
  });

  test('published modules are exactly the ones with approved content', () {
    String read(String f) => File('assets/content/$f').readAsStringSync();
    expect(parseDuas(read('duas/duas.json'), release: true).duas, isNotEmpty);
    expect(parseQuran(read('quran/surahs.json'), release: true).surahs, isNotEmpty);
    expect(publishable(parseLetters(read('arabic/letters.json')), release: true), isEmpty);
    expect(parseNames(read('names/names.json'), release: true), isEmpty);
    expect(parseLessons(read('lessons/lessons.json'), release: true), isEmpty);
    expect({for (final m in kModules) if (m.published) m.id}, {'duas', 'quran'});
  });

  test('routes point into the right tab', () {
    expect(moduleById('quran')!.route, '/learn/quran');
    expect(moduleById('quiz')!.route, '/play/quiz');
    expect(moduleById('stories')!.route, '/stories');
    expect(moduleById('nope'), isNull);
  });
}
