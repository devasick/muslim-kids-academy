import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../arabic/arabic_screens.dart' show quizRandomProvider;
import '../arabic/logic.dart' show quizStars;

class TextQuestion {
  const TextQuestion(this.prompt, this.options, this.answer);
  final String prompt;
  final List<String> options;

  /// Index into [options] of the right answer.
  final int answer;
}

/// Multiple-choice quiz: wrong picks fade and the child tries again; the score counts
/// first-try answers. [onFinished] gets (firstTry, total, stars).
class TextQuiz extends ConsumerStatefulWidget {
  const TextQuiz({super.key, required this.questions, required this.onFinished, this.resultActions = const []});
  final List<TextQuestion> questions;
  final void Function(int firstTry, int total, int stars) onFinished;
  final List<Widget> resultActions;
  @override
  ConsumerState<TextQuiz> createState() => _TextQuizState();
}

class _TextQuizState extends ConsumerState<TextQuiz> {
  late List<List<int>> _order;
  int _i = 0;
  int _firstTry = 0;
  final Set<int> _wrong = {};
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final rnd = ref.read(quizRandomProvider);
    _order = [for (final q in widget.questions) List.generate(q.options.length, (i) => i)..shuffle(rnd)];
    _i = 0;
    _firstTry = 0;
    _wrong.clear();
    _answered = false;
  }

  void _pick(int o) {
    if (_answered) return;
    setState(() {
      if (o == widget.questions[_i].answer) {
        _answered = true;
        if (_wrong.isEmpty) _firstTry++;
      } else {
        _wrong.add(o);
      }
    });
  }

  void _next() {
    setState(() {
      _i++;
      _wrong.clear();
      _answered = false;
    });
    if (_i == widget.questions.length) {
      widget.onFinished(_firstTry, widget.questions.length, quizStars(_firstTry, widget.questions.length));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final total = widget.questions.length;
    if (_i >= total) {
      final stars = quizStars(_firstTry, total);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MkaSpace.xl),
          child: Column(
            children: [
              const NoorKitten(size: 120),
              const SizedBox(height: MkaSpace.m),
              Text(
                stars > 0 ? l.quizCorrect : l.quizDone,
                key: const Key('quizResult'),
                textAlign: TextAlign.center,
                style: t.headlineMedium,
              ),
              const SizedBox(height: MkaSpace.s),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var s = 0; s < 3; s++)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Star8(size: 40, color: s < stars ? MkaColors.gold : MkaColors.white),
                    ),
                ],
              ),
              const SizedBox(height: MkaSpace.s),
              Text(l.quizScore(_firstTry, total), textAlign: TextAlign.center, style: t.bodyLarge),
              const SizedBox(height: MkaSpace.xl),
              FilledButton(key: const Key('playAgain'), onPressed: () => setState(_start), child: Text(l.playAgain)),
              const SizedBox(height: MkaSpace.s),
              ...widget.resultActions,
            ],
          ),
        ),
      );
    }
    final q = widget.questions[_i];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(MkaSpace.l),
          children: [
            Text(l.questionOf(_i + 1, total), textAlign: TextAlign.center, style: t.labelMedium),
            const SizedBox(height: MkaSpace.s),
            Text(q.prompt, key: const Key('quizPrompt'), textAlign: TextAlign.center, style: t.headlineSmall),
            const SizedBox(height: MkaSpace.l),
            for (final o in _order[_i])
              Padding(
                padding: const EdgeInsets.only(bottom: MkaSpace.s),
                child: Opacity(
                  opacity: _wrong.contains(o) ? 0.45 : 1,
                  child: MkaCard(
                    key: Key(o == q.answer ? 'opt_right' : 'opt_wrong_$o'),
                    color: _answered && o == q.answer ? MkaColors.mint : MkaColors.white,
                    semanticLabel: q.options[o],
                    onTap: () => _pick(o),
                    child: Row(
                      children: [
                        Expanded(child: Text(q.options[o], style: t.titleMedium)),
                        if (_answered && o == q.answer)
                          const Icon(Icons.check_circle_rounded, color: MkaColors.emerald),
                        if (_wrong.contains(o)) const Icon(Icons.close_rounded, color: MkaColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: MkaSpace.m),
            SizedBox(
              height: 40,
              child: Center(
                child: Text(
                  _answered ? l.quizCorrect : (_wrong.isNotEmpty ? l.quizTryAgain : ''),
                  key: const Key('quizFeedback'),
                  style: t.titleLarge,
                ),
              ),
            ),
            if (_answered) FilledButton(key: const Key('quizNext'), onPressed: _next, child: Text(l.next)),
          ],
        ),
      ),
    );
  }
}

/// Picks [n] questions at random (used by the Islamic Quiz).
List<T> pickRandom<T>(List<T> pool, int n, Random rnd) => (List.of(pool)..shuffle(rnd)).take(n).toList();
