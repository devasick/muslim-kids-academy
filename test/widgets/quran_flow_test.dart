import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/quran/quran_screens.dart';

import '../helpers.dart';
import 'arabic_flow_test.dart' show waitAsync;

void main() {
  testWidgets('Quran → surah, memorise mode hides verses, reciting completes it', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/learn/quran');
    await waitAsync(tester);
    expect(find.byType(QuranScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('surah_112')), 200, scrollable: mainScroll);
    await tester.tap(find.byKey(const Key('surah_112')));
    await waitAsync(tester);
    expect(find.byType(SurahScreen), findsOneWidget);
    expect(find.byKey(const Key('bismillah')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('verse_1')), 200, scrollable: mainScroll);
    expect(find.textContaining('Say, "He is Allah'), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggleMemorize')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Say, "He is Allah'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('verse_1')));
    await tester.tap(find.byKey(const Key('verse_1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Say, "He is Allah'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('recitedButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('recitedButton')));
    await waitAsync(tester);
    final p = app.container.read(activeProfileIdProvider)!;
    final progress = await tester.runAsync(() => app.db.watchProgressOf(p, kSurahType).first);
    expect(progress!['112']!.status, ProgressStatus.completed);
    expect(find.text('MashaAllah! You learned this surah.'), findsOneWidget);
  });

  testWidgets('Al-Fatihah in Arabic UI on a small phone', (tester) async {
    final app = await pumpApp(tester, onboarded: true, locale: 'ar', size: const Size(360, 740));
    await settle(tester);
    app.container.read(routerProvider).go('/learn/quran/1');
    await waitAsync(tester);
    expect(find.byKey(const Key('bismillah')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('verse_1')), 200, scrollable: mainScroll);
    expect(tester.takeException(), isNull);
  });
}
