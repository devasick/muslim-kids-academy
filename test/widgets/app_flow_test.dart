import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/settings/app_settings.dart';
import 'package:muslim_kids_academy/features/home/home_screen.dart';
import 'package:muslim_kids_academy/features/onboarding/onboarding_screen.dart';
import 'package:muslim_kids_academy/features/parents/parental_gate.dart';
import 'package:muslim_kids_academy/features/parents/parents_screen.dart';

import '../helpers.dart';

/// Random whose nextInt always returns 0 → gate question is always 3 × 3.
class _FixedRandom implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

void main() {
  testWidgets('first launch: splash → onboarding → setup → personalised home', (tester) async {
    final app = await pumpApp(tester);
    expect(find.text('Muslim Kids Academy'), findsOneWidget); // splash
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Welcome to Muslim Kids Academy'), findsOneWidget);

    for (final title in ['Learn', 'Play', 'Grow']) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(find.text("Let's begin!"));
    await tester.pumpAndSettle();

    await tester.tap(find.text('7–9 years'));
    await tester.enterText(find.byKey(const Key('nickname')), 'Zayd');
    await tester.scrollUntilVisible(find.byKey(const Key('finishSetup')), 200, scrollable: mainScroll);
    await tester.tap(find.byKey(const Key('finishSetup')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Assalamu Alaikum, Zayd!'), findsOneWidget);
    expect(app.container.read(settingsProvider).onboardingDone, isTrue);
    final profiles = await tester.runAsync(app.db.allProfiles);
    expect(profiles!.single.nickname, 'Zayd');
  });

  testWidgets('skip goes straight to setup', (tester) async {
    await pumpApp(tester);
    await settle(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text("Let's set things up"), findsOneWidget);
  });

  testWidgets('returning user lands on home with all 12 categories', (tester) async {
    await pumpApp(tester, onboarded: true);
    await settle(tester);
    expect(find.text('Assalamu Alaikum, Amina!'), findsOneWidget);
    for (final id in ['islam', 'quran', 'arabic', 'duas', 'salah', 'wudu', 'stories', 'quiz', 'games',
        'ramadan', 'manners', 'names']) {
      await tester.scrollUntilVisible(find.byKey(Key('cat_$id')), 200, scrollable: mainScroll);
      expect(find.byKey(Key('cat_$id')), findsOneWidget);
    }
  });

  testWidgets('bottom navigation reaches every tab and category cards open modules', (tester) async {
    await pumpApp(tester, onboarded: true);
    await settle(tester);
    for (final (label, expectText) in [
      ('Learn', 'What would you like to learn?'),
      ('Play', "Let's play and learn!"),
      ('Stories', 'Story library'),
      ('My Journey', 'Badges'),
    ]) {
      await tester.tap(find.bySemanticsLabel(label).last);
      await tester.pumpAndSettle();
      expect(find.text(expectText), findsOneWidget, reason: label);
    }
    await tester.tap(find.bySemanticsLabel('Home').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('cat_salah')), 200, scrollable: mainScroll);
    await tester.ensureVisible(find.byKey(const Key('cat_salah')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cat_salah')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lesson_five_prayers')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to learn?'), findsOneWidget);
  });

  testWidgets('no name: plain greeting', (tester) async {
    await pumpApp(tester, onboarded: true, nickname: null);
    await settle(tester);
    expect(find.text('Assalamu Alaikum'), findsOneWidget);
  });

  testWidgets('home shows stars earned from the database', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    final id = app.container.read(activeProfileIdProvider)!;
    await tester.runAsync(() async {
      await app.db.recordProgress(
          profileId: id, contentType: 'lesson', contentId: 'a', status: ProgressStatus.completed, stars: 3);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('3 stars'), findsWidgets);
    expect(find.text('1 lesson done'), findsOneWidget);
  });

  group('parental gate', () {
    Future<void> openGate(WidgetTester tester) async {
      await pumpApp(tester, onboarded: true, extra: [gateRandomProvider.overrideWithValue(_FixedRandom())]);
      await settle(tester);
      await tester.tap(find.byKey(const Key('parentsButton')));
      await tester.pumpAndSettle();
      expect(find.text('What is 3 × 3?'), findsOneWidget);
    }

    testWidgets('wrong answer stays locked', (tester) async {
      await openGate(tester);
      await tester.tap(find.byKey(const Key('gate_8')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('gate_ok')));
      await tester.pumpAndSettle();
      expect(find.byType(ParentsScreen), findsNothing);
      expect(find.text("Not quite. Here's a new one."), findsOneWidget);
    });

    testWidgets('correct answer opens Parents Area; delete all data restarts onboarding', (tester) async {
      await openGate(tester);
      await tester.tap(find.byKey(const Key('gate_9')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('gate_ok')));
      await tester.pumpAndSettle();
      expect(find.byType(ParentsScreen), findsOneWidget);

      await tester.scrollUntilVisible(find.byKey(const Key('deleteAll')), 200, scrollable: mainScroll);
      await tester.tap(find.byKey(const Key('deleteAll')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmDelete')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });
  });

  testWidgets('reduced motion setting disables animations app-wide', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    await app.container.read(settingsProvider.notifier).setReducedMotion(true);
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(HomeScreen));
    expect(MediaQuery.disableAnimationsOf(ctx), isTrue);
  });
}
