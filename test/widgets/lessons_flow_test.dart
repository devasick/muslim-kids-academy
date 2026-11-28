import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/catalog/modules.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/lessons/islamic_quiz_screen.dart';
import 'package:muslim_kids_academy/features/lessons/lesson_screens.dart';
import 'package:muslim_kids_academy/features/lessons/lessons.dart';

import '../helpers.dart';
import 'arabic_flow_test.dart' show waitAsync;

Future<void> answerAll(WidgetTester tester, int n) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(find.byKey(const Key('opt_right')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('quizNext')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quizNext')));
    await tester.pumpAndSettle();
  }
}

void main() {
  final raw = File('assets/content/lessons/lessons.json').readAsStringSync();

  test('every learn module has lessons; quizzes are well formed; release hides drafts', () {
    final all = parseLessons(raw, release: false);
    for (final m in ['islam', 'wudu', 'salah', 'ramadan', 'manners']) {
      expect(all.where((l) => l.module == m), isNotEmpty, reason: m);
      expect(moduleById(m)!.available, isTrue);
    }
    expect({for (final l in all) l.id}.length, all.length);
    for (final l in all) {
      expect(l.pages, isNotEmpty);
      for (final q in l.quiz) {
        expect(q.answer, inInclusiveRange(0, q.options.length - 1));
      }
    }
    expect(parseLessons(raw, release: true), isEmpty);
  });

  testWidgets('Wudu module → lesson pages → quiz → completed with 3 stars', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/learn/wudu');
    await waitAsync(tester);
    expect(find.byKey(const Key('lesson_wudu_steps')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lesson_wudu_steps')));
    await waitAsync(tester);
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.textContaining('Intention and Bismillah'), findsOneWidget);
    expect(find.byKey(const Key('quote')), findsOneWidget);

    final lesson = parseLessons(raw, release: false).firstWhere((l) => l.id == 'wudu_steps');
    for (var i = 0; i < lesson.pages.length; i++) {
      await tester.tap(find.byKey(const Key('nextPage')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('quizPrompt')), findsOneWidget);
    await answerAll(tester, lesson.quiz.length);
    expect(find.byKey(const Key('quizResult')), findsOneWidget);
    await waitAsync(tester);
    final p = app.container.read(activeProfileIdProvider)!;
    final progress = await tester.runAsync(() => app.db.watchProgressOf(p, kLessonType).first);
    expect(progress!['wudu_steps']!.status, ProgressStatus.completed);
    expect(progress['wudu_steps']!.stars, 3);
    expect(continueRoute('lesson', 'wudu_steps'), '/learn/lessons/lesson/wudu_steps');
  });

  testWidgets('Islamic Quiz plays a 10-question round', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/play/quiz');
    await waitAsync(tester);
    expect(find.byType(IslamicQuizScreen), findsOneWidget);
    expect(find.text('Question 1 of 10'), findsOneWidget);
    await answerAll(tester, kQuizRoundSize);
    expect(find.text('10 of 10 right on the first try'), findsOneWidget);
  });

  testWidgets('a lesson in Arabic on a small phone has no overflow', (tester) async {
    final app = await pumpApp(tester, onboarded: true, locale: 'ar', size: const Size(360, 740));
    await settle(tester);
    app.container.read(routerProvider).go('/learn/lessons/lesson/how_to_pray');
    await waitAsync(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('nextPage')));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stories tab lists made-up stories and opens one, labelled as fiction', (tester) async {
    await pumpApp(tester, onboarded: true);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Stories').last);
    await waitAsync(tester);
    expect(find.byKey(const Key('lesson_story_honest_amina')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lesson_story_honest_amina')));
    await waitAsync(tester);
    expect(find.text('A made-up story to help us learn good manners.'), findsOneWidget);
    expect(find.text('At the shop'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await waitAsync(tester);
    expect(find.text('Story library'), findsOneWidget);
  });
}
