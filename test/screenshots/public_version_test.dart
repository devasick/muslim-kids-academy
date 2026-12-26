@Tags(['screenshots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/content/provenance.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/onboarding/setup_screen.dart';

import '../helpers.dart';
import 'screenshots_test.dart' show loadFonts;

/// Every main screen as the public sees it, for a look before each release:
///   flutter test test/screenshots/public_version_test.dart --tags screenshots --run-skipped --update-goldens --dart-define=PUBLIC_PREVIEW=true
void main() {
  setUpAll(loadFonts);

  testWidgets('a new user gets through the introduction', (tester) async {
    await pumpApp(tester, locale: 'en');
    await settle(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.byType(SetupScreen), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('public version $locale', (tester) async {
      expect(kPublicBuild, isTrue, reason: 'run with --dart-define=PUBLIC_PREVIEW=true');
      final app = await pumpApp(tester, onboarded: true, locale: locale, size: const Size(412, 1500));
      await settle(tester);
      final router = app.container.read(routerProvider);
      for (final route in [
        '/home', '/learn', '/play', '/stories', '/journey', '/learn/duas', '/learn/duas/before_eating',
        '/learn/quran', '/learn/quran/112', '/learn/arabic', '/learn/islam', '/learn/names', '/play/quiz',
        '/play/games', '/play/games/memory', '/play/games/wudu-order', '/learn/salah',
      ]) {
        router.go(route);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp),
            matchesGoldenFile('../../build/public_version/${locale}_${route.substring(1).replaceAll('/', '_')}.png'));
      }
    });
  }
}
