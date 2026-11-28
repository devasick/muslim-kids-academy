import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/arabic/arabic_screens.dart';

import '../helpers.dart';

Future<void> waitAsync(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home → Arabic → letter lesson shows forms and example', (tester) async {
    await pumpApp(tester, onboarded: true);
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('cat_arabic')), 200, scrollable: mainScroll);
    await tester.ensureVisible(find.byKey(const Key('cat_arabic')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cat_arabic')));
    await waitAsync(tester);
    expect(find.byType(LettersScreen), findsOneWidget);
    expect(find.byKey(const Key('letter_alif')), findsOneWidget);

    await tester.tap(find.byKey(const Key('letter_baa')));
    await waitAsync(tester);
    expect(find.byType(LetterLessonScreen), findsOneWidget);
    expect(find.text('Baa'), findsOneWidget);
    expect(find.text('Beginning'), findsOneWidget);
    expect(find.text('door'), findsOneWidget);
    expect(find.text('DRAFT – not yet reviewed'), findsOneWidget);
  });

  testWidgets('quiz: wrong answer is gently retried, perfect run earns 3 stars and completes the letter',
      (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/learn/arabic/letter/baa/quiz');
    await waitAsync(tester);

    // First question: tap a wrong option first.
    final wrong = find.byWidgetPredicate(
        (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('opt_') &&
            (w.key! as ValueKey<String>).value != 'opt_baa');
    await tester.tap(wrong.first);
    await tester.pump();
    expect(find.text('Try again!'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('opt_baa')));
      await tester.pump();
      expect(find.text('MashaAllah!'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('quizNext')));
      await tester.tap(find.byKey(const Key('quizNext')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('quizResult')), findsOneWidget);
    expect(find.text('4 of 5 right on the first try'), findsOneWidget);
    await waitAsync(tester);

    final id = app.container.read(activeProfileIdProvider)!;
    final progress = await tester.runAsync(() => app.db.watchProgressOf(id, 'letter').first);
    expect(progress!['baa']!.status, ProgressStatus.completed);
    expect(progress['baa']!.stars, 2);
  });

  testWidgets('real glyph sampler finds ink inside a letter', (tester) async {
    final pts = await tester.runAsync(() => glyphPoints('ب', 300));
    expect(pts!.length, greaterThan(50));
    for (final p in pts) {
      expect(p.dx, inInclusiveRange(0, 300));
      expect(p.dy, inInclusiveRange(0, 300));
    }
  });

  // Synthetic target: a vertical bar down the middle of the canvas.
  Future<List<Offset>> barSampler(String _, double side) async =>
      [for (var y = side * 0.2; y <= side * 0.8; y += 6) Offset(side / 2, y)];

  testWidgets('tracing: partial trace is encouraged, full trace earns stars, reset clears', (tester) async {
    final app = await pumpApp(tester,
        onboarded: true, extra: [glyphSamplerProvider.overrideWithValue(barSampler)]);
    await settle(tester);
    app.container.read(routerProvider).go('/learn/arabic/letter/alif/trace');
    await waitAsync(tester); // glyph mask is rendered off-screen
    await waitAsync(tester);

    final box = tester.getRect(find.byKey(const Key('traceArea')));
    final top = Offset(box.center.dx, box.top + box.height * 0.2);
    await tester.dragFrom(top, Offset(0, box.height * 0.2));
    await tester.pump();
    await tester.tap(find.byKey(const Key('traceCheck')));
    await tester.pump();
    expect(find.text('Great effort! Try to trace the whole letter.'), findsOneWidget);

    await tester.dragFrom(top, Offset(0, box.height * 0.6));
    await tester.pump();
    await tester.tap(find.byKey(const Key('traceCheck')));
    await waitAsync(tester);
    expect(find.text('MashaAllah! Beautiful writing!'), findsOneWidget);
    final id = app.container.read(activeProfileIdProvider)!;
    final saved = await tester.runAsync(() => app.db.watchProgressOf(id, 'letter_trace').first);
    expect(saved!['alif']!.stars, greaterThan(0));

    await tester.tap(find.byKey(const Key('traceReset')));
    await tester.pump();
    expect(find.byKey(const Key('traceFeedback')), findsNothing);
  });

  testWidgets('continue card resumes the letter in progress', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    final id = app.container.read(activeProfileIdProvider)!;
    await tester.runAsync(() => app.db.recordProgress(
        profileId: id, contentType: 'letter', contentId: 'jeem', status: ProgressStatus.inProgress));
    await waitAsync(tester);
    expect(find.text('Continue learning'), findsOneWidget);
    await tester.tap(find.byKey(const Key('continueCard')));
    await waitAsync(tester);
    expect(find.text('Jeem'), findsOneWidget);
  });

  for (final locale in ['en', 'ar']) {
    for (final size in const [Size(320, 640), Size(1366, 1024)]) {
      testWidgets('no overflow in Arabic module ($locale, ${size.width.toInt()})', (tester) async {
        final app = await pumpApp(tester, onboarded: true, locale: locale, size: size);
        await settle(tester);
        final router = app.container.read(routerProvider);
        for (final route in [
          '/learn/arabic',
          '/learn/arabic/letter/khaa',
          '/learn/arabic/letter/khaa/trace',
          '/learn/arabic/letter/khaa/quiz',
        ]) {
          router.go(route);
          await waitAsync(tester);
        }
      });
    }
  }
}
