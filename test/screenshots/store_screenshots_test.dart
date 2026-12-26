@Tags(['screenshots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/content/provenance.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';

import '../helpers.dart';
import 'screenshots_test.dart' show loadFonts;

/// Google Play phone screenshots, 1080×1920 (9:16):
///   flutter test test/screenshots/store_screenshots_test.dart --tags screenshots --run-skipped --update-goldens --dart-define=PUBLIC_PREVIEW=true
void main() {
  setUpAll(loadFonts);

  testWidgets('play phone screenshots', (tester) async {
    expect(kPublicBuild, isTrue, reason: 'store pictures must show only what the public gets');
    final app = await pumpApp(tester,
        onboarded: true,
        size: const Size(540, 960),
        dpr: 2);
    await settle(tester);
    final router = app.container.read(routerProvider);
    var n = 1;
    for (final route in [
      '/home',
      '/learn/duas',
      '/learn/duas/after_eating',
      '/learn/quran',
      '/learn/quran/112',
    ]) {
      router.go(route);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pumpAndSettle();
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('../../docs/play/phone_${n++}.png'));
    }
  });
}
