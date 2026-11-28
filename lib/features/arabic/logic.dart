import 'dart:math';
import 'dart:ui';

import 'letters.dart';

/// Scores a tracing attempt against sample points taken from inside the letter glyph.
class TraceScorer {
  TraceScorer(this.target, {this.tolerance = 20}) {
    for (final p in target) {
      _grid.putIfAbsent(_cell(p), () => []).add(p);
    }
  }

  final List<Offset> target;
  final double tolerance;
  final Map<(int, int), List<Offset>> _grid = {};

  (int, int) _cell(Offset p) => ((p.dx / tolerance).floor(), (p.dy / tolerance).floor());

  bool _nearTarget(Offset p) {
    final (cx, cy) = _cell(p);
    for (var dx = -1; dx <= 1; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        for (final t in _grid[(cx + dx, cy + dy)] ?? const <Offset>[]) {
          if ((t - p).distance <= tolerance) return true;
        }
      }
    }
    return false;
  }

  /// Points every few pixels along each stroke, so fast swipes still count.
  static List<Offset> densify(List<List<Offset>> strokes, {double step = 4}) {
    final out = <Offset>[];
    for (final s in strokes) {
      if (s.isEmpty) continue;
      out.add(s.first);
      for (var i = 1; i < s.length; i++) {
        final a = s[i - 1], b = s[i];
        final n = max(1, ((b - a).distance / step).ceil());
        for (var k = 1; k <= n; k++) {
          out.add(Offset.lerp(a, b, k / n)!);
        }
      }
    }
    return out;
  }

  TraceResult score(List<List<Offset>> strokes) {
    final ink = densify(strokes);
    if (ink.isEmpty || target.isEmpty) return const TraceResult(0, 0);
    // Coverage: share of glyph points that have ink nearby.
    final inkScorer = TraceScorer(ink, tolerance: tolerance);
    final covered = target.where(inkScorer._nearTarget).length;
    // Outside: share of ink far away from the glyph.
    final outside = ink.where((p) => !_nearTarget(p)).length;
    return TraceResult(covered / target.length, outside / ink.length);
  }
}

class TraceResult {
  const TraceResult(this.coverage, this.outside);
  final double coverage;
  final double outside;

  bool get passed => coverage >= 0.7 && outside <= 0.35;
  int get stars => !passed
      ? 0
      : coverage >= 0.85
          ? 3
          : 2;
}

enum LetterQuestionType { findLetter, whichLetter, startsWith }

class LetterQuestion {
  const LetterQuestion(this.type, this.answer, this.options);
  final LetterQuestionType type;
  final ArabicLetter answer;

  /// Always contains [answer]; shuffled.
  final List<ArabicLetter> options;
}

/// Builds a short recognition quiz about [target] using other letters as distractors.
List<LetterQuestion> buildLetterQuiz(ArabicLetter target, List<ArabicLetter> all, Random rnd,
    {int optionCount = 4}) {
  final others = all.where((l) => l.id != target.id).toList();
  List<ArabicLetter> opts() {
    final pick = (others.toList()..shuffle(rnd)).take(optionCount - 1).toList()..add(target);
    return pick..shuffle(rnd);
  }

  final types = [
    LetterQuestionType.findLetter,
    LetterQuestionType.whichLetter,
    if (target.examples.isNotEmpty) LetterQuestionType.startsWith,
    LetterQuestionType.findLetter,
    LetterQuestionType.whichLetter,
  ];
  return [for (final t in types) LetterQuestion(t, target, opts())];
}

/// Stars for first-try correct answers: effort is always celebrated, never punished.
int quizStars(int correct, int total) {
  final r = total == 0 ? 0 : correct / total;
  return r >= 1
      ? 3
      : r >= 0.8
          ? 2
          : r >= 0.6
              ? 1
              : 0;
}
