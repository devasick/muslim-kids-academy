import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/core/content/provenance.dart';
import 'package:muslim_kids_academy/features/arabic/letters.dart';
import 'package:muslim_kids_academy/features/arabic/logic.dart';

void main() {
  final letters = parseLetters(File('assets/content/arabic/letters.json').readAsStringSync());

  group('letters content', () {
    test('28 letters in alphabetical order with unique ids', () {
      expect(letters, hasLength(28));
      expect(letters.map((l) => l.order), List.generate(28, (i) => i + 1));
      expect(letters.map((l) => l.id).toSet(), hasLength(28));
      expect(letters.first.letter, 'ا');
      expect(letters.last.letter, 'ي');
    });

    test('every example word starts with its letter (alif may carry hamza)', () {
      for (final l in letters) {
        expect(l.examples, isNotEmpty, reason: l.id);
        final starts = l.letter == 'ا' ? ['ا', 'أ', 'إ', 'آ'] : [l.letter];
        for (final e in l.examples) {
          expect(starts.any(e.word.startsWith), isTrue, reason: '${l.id}: ${e.word}');
        }
      }
    });

    test('positional forms respect non-joining letters', () {
      final alif = letters.first;
      final baa = letters[1];
      expect(alif.joinsNext, isFalse);
      expect(alif.initial, alif.isolated);
      expect(alif.medial, alif.finalForm);
      expect(baa.joinsNext, isTrue);
      expect(baa.initial, 'ب‍');
      expect(baa.medial, '‍ب‍');
    });

    test('all shipped letters are still drafts and are hidden from release builds', () {
      expect(letters.every((l) => l.review.status == ReviewStatus.draft), isTrue);
      expect(publishable(letters, release: true), isEmpty);
      expect(publishable(letters, release: false), hasLength(28));
    });
  });

  group('TraceScorer', () {
    // Target: a horizontal bar from x=50..250 at y=100.
    final bar = [for (var x = 50.0; x <= 250; x += 5) Offset(x, 100)];
    final scorer = TraceScorer(bar, tolerance: 15);

    test('tracing the whole shape passes with 3 stars', () {
      final r = scorer.score([
        [const Offset(48, 102), const Offset(252, 98)]
      ]);
      expect(r.coverage, greaterThan(0.95));
      expect(r.passed, isTrue);
      expect(r.stars, 3);
    });

    test('tracing half the shape is encouraged to continue', () {
      final r = scorer.score([
        [const Offset(50, 100), const Offset(150, 100)]
      ]);
      expect(r.coverage, closeTo(0.5, 0.1));
      expect(r.passed, isFalse);
      expect(r.stars, 0);
    });

    test('scribbling everywhere does not pass', () {
      final r = scorer.score([
        [const Offset(50, 100), const Offset(250, 100)],
        [const Offset(0, 0), const Offset(300, 300), const Offset(0, 300), const Offset(300, 0)],
      ]);
      expect(r.coverage, greaterThan(0.9));
      expect(r.outside, greaterThan(0.35));
      expect(r.passed, isFalse);
    });

    test('no ink scores zero', () => expect(scorer.score([]).coverage, 0));
  });

  group('letter quiz', () {
    test('5 questions, 4 unique options each, always containing the answer', () {
      final baa = letters[1];
      final qs = buildLetterQuiz(baa, letters, Random(42));
      expect(qs, hasLength(5));
      for (final q in qs) {
        expect(q.answer.id, 'baa');
        expect(q.options.map((o) => o.id).toSet(), hasLength(4));
        expect(q.options.map((o) => o.id), contains('baa'));
      }
      expect(qs.map((q) => q.type), contains(LetterQuestionType.startsWith));
    });

    test('stars reward effort without punishing', () {
      expect(quizStars(5, 5), 3);
      expect(quizStars(4, 5), 2);
      expect(quizStars(3, 5), 1);
      expect(quizStars(0, 5), 0);
      expect(quizStars(0, 0), 0);
    });
  });
}
