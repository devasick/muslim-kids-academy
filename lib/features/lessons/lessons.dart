import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/content/provenance.dart';
import 'text_quiz.dart';

class Tr {
  const Tr(this.en, this.ar);
  final String en;
  final String ar;
  String of(bool arabic) => arabic ? ar : en;
  factory Tr.fromJson(Map<String, dynamic> j) => Tr(j['en'] as String, j['ar'] as String);
}

class Quote {
  const Quote(this.ar, this.en, this.ref, this.quranic, this.credit);
  final String ar;
  final String en;
  final String ref;
  final bool quranic;

  /// Attribution (and any footnotes) shown under the reference.
  final String credit;
}

class LessonPage {
  const LessonPage(this.emoji, this.title, this.body, this.quote);
  final String emoji;
  final Tr title;
  final Tr body;
  final Quote? quote;
}

class QuizItem {
  const QuizItem(this.q, this.options, this.answer);
  final Tr q;
  final List<Tr> options;
  final int answer;
  TextQuestion of(bool arabic) => TextQuestion(q.of(arabic), [for (final o in options) o.of(arabic)], answer);
}

class Lesson implements Reviewable {
  const Lesson({
    required this.id,
    required this.module,
    required this.emoji,
    required this.title,
    required this.steps,
    this.fiction = false,
    required this.pages,
    required this.quiz,
    required this.review,
  });
  final String id;
  final String module;
  final String emoji;
  final Tr title;

  /// Pages are numbered steps (wudu, salah) rather than a story.
  final bool steps;

  /// A made-up moral story, labelled as such in the app.
  final bool fiction;
  final List<LessonPage> pages;
  final List<QuizItem> quiz;
  @override
  final Review review;

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
    id: j['id'] as String,
    module: j['module'] as String,
    emoji: j['emoji'] as String,
    title: Tr.fromJson(j['title'] as Map<String, dynamic>),
    steps: j['steps'] as bool? ?? false,
    fiction: j['fiction'] as bool? ?? false,
    pages: [
      for (final p in j['pages'] as List)
        LessonPage(
          p['emoji'] as String,
          Tr.fromJson(p['title'] as Map<String, dynamic>),
          Tr.fromJson(p['body'] as Map<String, dynamic>),
          p['quote'] == null
              ? null
              : Quote(
                  p['quote']['ar'] as String,
                  p['quote']['en'] as String,
                  p['quote']['ref'] as String,
                  p['quote']['quranic'] as bool,
                  p['quote']['credit'] as String,
                ),
        ),
    ],
    quiz: [
      for (final q in j['quiz'] as List)
        QuizItem(Tr.fromJson(q['q'] as Map<String, dynamic>), [
          for (final o in q['options'] as List) Tr.fromJson(o as Map<String, dynamic>),
        ], q['answer'] as int),
    ],
    review: Review.fromJson(j['review'] as Map<String, dynamic>?),
  );
}

List<Lesson> parseLessons(String json, {bool? release}) {
  final all = [
    for (final l in (jsonDecode(json) as Map<String, dynamic>)['lessons'] as List)
      Lesson.fromJson(l as Map<String, dynamic>),
  ];
  return release == null ? publishable(all) : publishable(all, release: release);
}

final lessonsAssetProvider = Provider<Future<String>>(
  (_) => rootBundle.loadString('assets/content/lessons/lessons.json'),
);

final lessonsProvider = FutureProvider<List<Lesson>>(
  (ref) async => parseLessons(await ref.watch(lessonsAssetProvider)),
);
