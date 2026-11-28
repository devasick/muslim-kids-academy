import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/core/catalog/modules.dart';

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

  test('routes point into the right tab', () {
    expect(moduleById('quran')!.route, '/learn/quran');
    expect(moduleById('quiz')!.route, '/play/quiz');
    expect(moduleById('stories')!.route, '/stories');
    expect(moduleById('nope'), isNull);
  });
}
