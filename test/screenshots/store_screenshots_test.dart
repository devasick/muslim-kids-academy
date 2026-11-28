@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';

import '../helpers.dart';
import 'screenshots_test.dart' show loadFonts;

/// Google Play phone screenshots, 1080×1920 (9:16):
///   flutter test test/screenshots/store_screenshots_test.dart --tags screenshots --run-skipped --update-goldens
void main() {
  setUpAll(loadFonts);

  testWidgets('play phone screenshots', (tester) async {
    // Store screenshots show content as it looks once approved (no DRAFT ribbon).
    final approved = File('assets/content/arabic/letters.json')
        .readAsStringSync()
        .replaceAll('"status": "draft"', '"status": "approved"');
    final app = await pumpApp(tester,
        onboarded: true,
        size: const Size(540, 960),
        dpr: 2,
        lettersJson: approved);
    await settle(tester);
    final router = app.container.read(routerProvider);
    var n = 1;
    for (final route in [
      '/home',
      '/learn/arabic',
      '/learn/arabic/letter/jeem',
      '/learn/arabic/letter/baa/trace',
      '/learn/arabic/letter/baa/quiz',
    ]) {
      router.go(route);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pumpAndSettle();
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('../../docs/play/phone_${n++}.png'));
    }
  });
}
