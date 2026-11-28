import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/app.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/settings/app_settings.dart';
import 'package:muslim_kids_academy/features/arabic/letters.dart';
import 'package:muslim_kids_academy/features/duas/duas.dart';
import 'package:muslim_kids_academy/features/quran/quran.dart';
import 'package:muslim_kids_academy/features/names/names.dart';
import 'package:muslim_kids_academy/features/lessons/lessons.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

class TestApp {
  TestApp(this.db, this.prefs, this.container);
  final AppDatabase db;
  final SharedPreferences prefs;
  final ProviderContainer container;
}

/// Pumps the full app with an in-memory DB and mock prefs.
/// [onboarded] creates a profile and skips onboarding.
Future<TestApp> pumpApp(
  WidgetTester tester, {
  bool onboarded = false,
  String? locale,
  String? nickname = 'Amina',
  Size size = const Size(400, 860),
  double dpr = 1,
  String? lettersJson,
  List<Override> extra = const [],
}) async {
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);

  final db = memoryDb();
  final values = <String, Object>{};
  if (locale != null) values['localeCode'] = locale;
  if (onboarded) {
    final id = await tester.runAsync(
        () => db.createProfile(nickname: nickname, avatarId: 2, ageGroup: AgeGroup.age7to9));
    values['onboardingDone'] = true;
    values['activeProfileId'] = id!;
  }
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
    databaseProvider.overrideWithValue(db),
    // Asset loads don't complete inside fake-async; read content files directly.
    lettersAssetProvider.overrideWithValue(
        Future.value(lettersJson ?? File('assets/content/arabic/letters.json').readAsStringSync())),
    duasAssetProvider.overrideWithValue(Future.value(File('assets/content/duas/duas.json').readAsStringSync())),
    quranAssetProvider.overrideWithValue(Future.value(File('assets/content/quran/surahs.json').readAsStringSync())),
    namesAssetProvider.overrideWithValue(Future.value(File('assets/content/names/names.json').readAsStringSync())),
    lessonsAssetProvider.overrideWithValue(Future.value(File('assets/content/lessons/lessons.json').readAsStringSync())),
    ...extra,
  ]);
  addTearDown(() async {
    container.dispose();
    await db.close();
  });
  await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MuslimKidsAcademyApp()));
  return TestApp(db, prefs, container);
}

/// Lets splash timer and drift streams settle.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// The outermost scrollable on screen (ignores nested, non-scrolling grids).
Finder get mainScroll => find.byType(Scrollable).first;
