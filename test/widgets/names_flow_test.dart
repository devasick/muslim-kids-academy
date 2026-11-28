import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/names/names.dart';
import 'package:muslim_kids_academy/features/names/names_screens.dart';

import '../helpers.dart';
import 'arabic_flow_test.dart' show waitAsync;

void main() {
  test('99 names in order; release hides drafts', () {
    final raw = File('assets/content/names/names.json').readAsStringSync();
    final all = parseNames(raw, release: false);
    expect([for (final n in all) n.n], List.generate(99, (i) => i + 1));
    expect(all.first.quranRefs, contains('1:3'));
    expect(parseNames(raw, release: true), isEmpty);
  });

  testWidgets('names grid → detail → learn → next', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/learn/names');
    await waitAsync(tester);
    expect(find.byType(NamesScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('name_1')));
    await waitAsync(tester);
    expect(find.text('The Beneficent'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learnedName')));
    await waitAsync(tester);
    final p = app.container.read(activeProfileIdProvider)!;
    final progress = await tester.runAsync(() => app.db.watchProgressOf(p, kNameType).first);
    expect(progress!['1']!.status, ProgressStatus.completed);
    await tester.ensureVisible(find.byKey(const Key('nextName')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nextName')));
    await waitAsync(tester);
    expect(find.text('The Merciful'), findsOneWidget);
  });
}
