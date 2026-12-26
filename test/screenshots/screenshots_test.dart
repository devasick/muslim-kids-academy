@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:muslim_kids_academy/core/router/app_router.dart';

import '../helpers.dart';

/// Renders real-font screenshots for design review:
///   flutter test test/screenshots --update-goldens --tags screenshots
Future<void> loadFonts() async {
  for (final (family, file) in [
    ('Nunito', 'assets/fonts/Nunito.ttf'),
    ('NotoNaskhArabic', 'assets/fonts/NotoNaskhArabic.ttf'),
    ('AmiriQuran', 'assets/fonts/AmiriQuran.ttf'),
  ]) {
    final loader = FontLoader(family)..addFont(rootBundle.load(file));
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  // Device emoji font stand-in so example-word pictures render in screenshots.
  final emoji = File('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf');
  if (emoji.existsSync()) {
    final bytes = emoji.readAsBytesSync();
    final l = FontLoader('NotoColorEmoji')..addFont(Future.value(ByteData.sublistView(bytes)));
    await l.load();
  }
}

void main() {
  setUpAll(loadFonts);
  const phone = Size(412, 915);
  const tablet = Size(1024, 1366);

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/$name.png'));
  }

  for (final locale in ['en', 'ar']) {
    testWidgets('home $locale', (tester) async {
      await pumpApp(tester, onboarded: true, locale: locale, nickname: locale == 'ar' ? 'مريم' : 'Amina', size: phone);
      await settle(tester);
      await shot(tester, 'home_$locale');
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -700));
      await shot(tester, 'home_scrolled_$locale');
    });
    testWidgets('onboarding $locale', (tester) async {
      await pumpApp(tester, locale: locale, size: phone);
      await tester.pump(const Duration(milliseconds: 900));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/splash_$locale.png'));
      await settle(tester);
      await shot(tester, 'onboarding1_$locale');
      await tester.tap(find.byType(FilledButton));
      await shot(tester, 'onboarding2_$locale');
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
      }
      await shot(tester, 'setup_$locale');
    });
  }

  testWidgets('tablet home', (tester) async {
    await pumpApp(tester, onboarded: true, size: tablet);
    await settle(tester);
    await shot(tester, 'home_tablet_en');
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('arabic module $locale', (tester) async {
      final app = await pumpApp(tester, onboarded: true, locale: locale, size: phone);
      await settle(tester);
      final router = app.container.read(routerProvider);
      for (final (route, name) in [
        ('/learn/arabic', 'letters'),
        ('/learn/arabic/letter/jeem', 'lesson'),
        ('/learn/arabic/letter/jeem/trace', 'trace'),
        ('/learn/arabic/letter/jeem/quiz', 'quiz'),
      ]) {
        router.go(route);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await shot(tester, '${name}_$locale');
      }
    });
  }

  for (final locale in ['en', 'ar']) {
    testWidgets('duas module $locale', (tester) async {
      final app = await pumpApp(tester, onboarded: true, locale: locale, size: phone);
      await settle(tester);
      final router = app.container.read(routerProvider);
      for (final (route, name) in [
        ('/learn/duas', 'duas'),
        ('/learn/duas/after_eating', 'dua_hisn'),
        ('/learn/duas/parents_mercy', 'dua_quran'),
        ('/learn/duas/riding', 'dua_riding'),
        ('/learn/duas/entering_mosque', 'dua_mosque'),
        ('/learn/quran', 'quran'),
        ('/learn/quran/112', 'surah_112'),
        ('/learn/quran/1', 'surah_1'),
        ('/learn/names', 'names'),
        ('/learn/names/1', 'name_1'),
        ('/learn/salah', 'salah'),
        ('/learn/salah/lesson/how_to_pray', 'lesson_salah'),
        ('/play/quiz', 'islamic_quiz'),
        ('/play/games', 'games'),
        ('/play/games/wudu-order', 'game_wudu'),
        ('/play/games/memory', 'game_memory'),
        ('/stories', 'stories'),
        ('/stories/story_noor_kitten', 'story'),
      ]) {
        router.go(route);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await shot(tester, '${name}_$locale');
      }
    });
  }

  testWidgets('tabs and gate', (tester) async {
    await pumpApp(tester, onboarded: true, size: phone);
    await settle(tester);
    final nav = find.descendant(of: find.byType(Row).last, matching: find.byType(InkWell));
    await tester.tap(nav.at(1));
    await shot(tester, 'learn_en');
    await tester.tap(nav.at(4));
    await shot(tester, 'journey_en');
    await tester.tap(nav.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('parentsButton')));
    await shot(tester, 'gate_en');
  });
}
