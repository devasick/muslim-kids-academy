import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../hubs/module_screen.dart';
import 'letters.dart';
import 'logic.dart';

const _arabicFont = 'NotoNaskhArabic';

TextStyle arabicStyle(double size, {Color color = MkaColors.text, FontWeight weight = FontWeight.w700}) =>
    TextStyle(fontFamily: _arabicFont, fontSize: size, color: color, fontWeight: weight, height: 1.4);

TextStyle _emoji(double size) =>
    TextStyle(fontSize: size, fontFamilyFallback: const ['NotoColorEmoji', 'Apple Color Emoji']);

bool _isArabicUi(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

/// Letter name in the child's UI language.
String letterName(BuildContext c, ArabicLetter l) => _isArabicUi(c) ? l.nameAr : l.nameTranslit;

Future<void> _record(WidgetRef ref, String type, String id, ProgressStatus status, {int stars = 0, int? score}) async {
  final profile = ref.read(activeProfileIdProvider);
  if (profile == null) return;
  await ref.read(databaseProvider).recordProgress(
      profileId: profile, contentType: type, contentId: id, status: status, stars: stars, score: score);
}

class _LettersBody extends ConsumerWidget {
  const _LettersBody({required this.builder});
  final Widget Function(List<ArabicLetter>) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(lettersProvider).when(
        data: (letters) => letters.isEmpty ? const Center(child: ComingSoonPanel()) : builder(letters),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: ComingSoonPanel()),
      );
}

PreferredSizeWidget moduleBar(BuildContext context, String title, {String fallback = '/learn'}) => AppBar(
      backgroundColor: Colors.transparent,
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go(fallback)),
    );

class DraftRibbon extends StatelessWidget {
  const DraftRibbon({super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: MkaSpace.m),
        padding: const EdgeInsets.symmetric(horizontal: MkaSpace.m, vertical: MkaSpace.xs),
        decoration: BoxDecoration(color: const Color(0xFFFFF3CD), borderRadius: BorderRadius.circular(MkaRadii.sm)),
        child: Text(AppLocalizations.of(context).draftBadge,
            textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelMedium),
      );
}

// ───────────────────────── Letter grid ─────────────────────────

class LettersScreen extends ConsumerWidget {
  const LettersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final progress = ref.watch(progressOfTypeProvider('letter')).value ?? const {};
    return Scaffold(
      backgroundColor: MkaColors.peach,
      appBar: moduleBar(context, l.arabicLettersTitle),
      body: _LettersBody(
        builder: (letters) => LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 900 ? 7 : c.maxWidth >= 600 ? 5 : 4;
          // Arabic order always runs right-to-left, whatever the UI language.
          return Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.count(
              padding: const EdgeInsets.all(MkaSpace.l),
              crossAxisCount: cols,
              mainAxisSpacing: MkaSpace.m,
              crossAxisSpacing: MkaSpace.m,
              childAspectRatio: 0.82,
              children: [
                for (final letter in letters)
                  _LetterTile(
                    letter: letter,
                    done: progress[letter.id]?.status == ProgressStatus.completed,
                    stars: progress[letter.id]?.stars ?? 0,
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, required this.done, required this.stars});
  final ArabicLetter letter;
  final bool done;
  final int stars;
  @override
  Widget build(BuildContext context) => MkaCard(
        key: Key('letter_${letter.id}'),
        padding: const EdgeInsets.all(MkaSpace.xs),
        color: done ? MkaColors.mint : MkaColors.white,
        semanticLabel: letterName(context, letter),
        onTap: () => context.go('/learn/arabic/letter/${letter.id}'),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: FittedBox(child: Text(letter.letter, style: arabicStyle(40, color: MkaColors.forest)))),
          Text(letterName(context, letter),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium),
          SizedBox(
            height: 14,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < stars.clamp(0, 3); i++) const Star8(size: 12),
            ]),
          ),
        ]),
      );
}

// ───────────────────────── Letter lesson ─────────────────────────

class LetterLessonScreen extends ConsumerStatefulWidget {
  const LetterLessonScreen({super.key, required this.letterId});
  final String letterId;
  @override
  ConsumerState<LetterLessonScreen> createState() => _LetterLessonScreenState();
}

class _LetterLessonScreenState extends ConsumerState<LetterLessonScreen> {
  @override
  void initState() {
    super.initState();
    _record(ref, 'letter', widget.letterId, ProgressStatus.inProgress);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: MkaColors.cream,
      appBar: moduleBar(context, l.arabicLettersTitle, fallback: '/learn/arabic'),
      body: _LettersBody(builder: (letters) {
        final letter = letters.where((x) => x.id == widget.letterId).firstOrNull;
        if (letter == null) return const Center(child: ComingSoonPanel());
        final forms = [
          (l.formIsolated, letter.isolated),
          (l.formInitial, letter.initial),
          (l.formMedial, letter.medial),
          (l.formFinal, letter.finalForm),
        ];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
              if (!letter.review.approved) const DraftRibbon(),
              MkaCard(
                color: MkaColors.peach,
                semanticLabel: letterName(context, letter),
                child: Column(children: [
                  Text(letter.letter, style: arabicStyle(120, color: MkaColors.forest)),
                  Text(letter.nameAr, style: arabicStyle(28)),
                  Text(letter.nameTranslit, style: t.titleLarge),
                ]),
              ),
              SectionTitle(l.letterForms),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Row(children: [
                  for (final f in forms)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: MkaSpace.xs),
                        child: MkaCard(
                          padding: const EdgeInsets.symmetric(vertical: MkaSpace.s, horizontal: MkaSpace.xs),
                          child: Column(children: [
                            Text(f.$2, style: arabicStyle(40, color: MkaColors.emerald)),
                            FittedBox(child: Text(f.$1, style: t.labelMedium)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
              if (letter.examples.isNotEmpty) ...[
                SectionTitle(l.exampleWords),
                for (final e in letter.examples)
                  MkaCard(
                    color: MkaColors.sky,
                    child: Row(children: [
                      if (e.emoji != null)
                        ExcludeSemantics(child: Text(e.emoji!, style: _emoji(48))),
                      const SizedBox(width: MkaSpace.l),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(e.word, style: arabicStyle(34)),
                          Text(e.translit, style: t.bodyLarge),
                          if (!_isArabicUi(context))
                            Text(e.meaningEn, style: t.bodyMedium?.copyWith(color: MkaColors.textMuted)),
                        ]),
                      ),
                    ]),
                  ),
              ],
              const SizedBox(height: MkaSpace.xl),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('traceButton'),
                    onPressed: () => context.go('/learn/arabic/letter/${letter.id}/trace'),
                    icon: const Icon(Icons.gesture_rounded),
                    label: Text(l.traceIt),
                  ),
                ),
                const SizedBox(width: MkaSpace.m),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('quizButton'),
                    style: FilledButton.styleFrom(backgroundColor: MkaColors.forest),
                    onPressed: () => context.go('/learn/arabic/letter/${letter.id}/quiz'),
                    icon: const Icon(Icons.quiz_rounded),
                    label: Text(l.quizIt),
                  ),
                ),
              ]),
            ]),
          ),
        );
      }),
    );
  }
}

// ───────────────────────── Tracing ─────────────────────────

/// Lays out the guide glyph so the on-screen guide and the scoring mask match exactly.
(TextPainter, Offset) layoutGlyph(String glyph, double side) {
  final tp = TextPainter(
    text: TextSpan(text: glyph, style: arabicStyle(side * 0.6, weight: FontWeight.w400)),
    textDirection: TextDirection.rtl,
  )..layout();
  return (tp, Offset((side - tp.width) / 2, (side - tp.height) / 2));
}

/// Sample points inside the rendered glyph, used as the tracing target.
Future<List<Offset>> glyphPoints(String glyph, double side, {double step = 6}) async {
  final rec = ui.PictureRecorder();
  final (tp, off) = layoutGlyph(glyph, side);
  tp.paint(Canvas(rec), off);
  final px = side.ceil();
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData();
  img.dispose();
  if (data == null) return const [];
  final pts = <Offset>[];
  for (var y = 0.0; y < px; y += step) {
    for (var x = 0.0; x < px; x += step) {
      if (data.getUint8((y.toInt() * px + x.toInt()) * 4 + 3) > 100) pts.add(Offset(x, y));
    }
  }
  return pts;
}

class TraceScreen extends ConsumerWidget {
  const TraceScreen({super.key, required this.letterId});
  final String letterId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: MkaColors.mint,
      appBar: moduleBar(context, l.traceIt, fallback: '/learn/arabic/letter/$letterId'),
      body: _LettersBody(builder: (letters) {
        final letter = letters.where((x) => x.id == letterId).firstOrNull;
        if (letter == null) return const Center(child: ComingSoonPanel());
        return TracingCanvas(
          glyph: letter.letter,
          onResult: (r) {
            if (r.passed) _record(ref, 'letter_trace', letter.id, ProgressStatus.completed, stars: r.stars);
          },
        );
      }),
    );
  }
}

typedef GlyphSampler = Future<List<Offset>> Function(String glyph, double side);

/// Off-screen rendering can't complete inside widget-test fake async, so tests override this.
final glyphSamplerProvider = Provider<GlyphSampler>((_) => glyphPoints);

/// Reusable finger-tracing canvas with guide, reset and check.
class TracingCanvas extends ConsumerStatefulWidget {
  const TracingCanvas({super.key, required this.glyph, this.onResult});
  final String glyph;
  final ValueChanged<TraceResult>? onResult;
  @override
  ConsumerState<TracingCanvas> createState() => _TracingCanvasState();
}

class _TracingCanvasState extends ConsumerState<TracingCanvas> {
  final List<List<Offset>> _strokes = [];
  TraceScorer? _scorer;
  double _side = 0;
  TraceResult? _result;

  Future<void> _prepare(double side) async {
    _side = side;
    final pts = await ref.read(glyphSamplerProvider)(widget.glyph, side);
    if (mounted && side == _side) setState(() => _scorer = TraceScorer(pts, tolerance: side * 0.05));
  }

  void _check() {
    final s = _scorer;
    if (s == null) return;
    final r = s.score(_strokes);
    setState(() => _result = r);
    widget.onResult?.call(r);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, c) {
      final side = min(min(c.maxWidth - 32, c.maxHeight - 220), 440.0).clamp(200.0, 440.0).floorToDouble();
      if (side != _side) _prepare(side);
      final r = _result;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(MkaSpace.l),
        child: Column(children: [
          Text(l.traceInstruction, textAlign: TextAlign.center, style: t.titleMedium),
          const SizedBox(height: MkaSpace.m),
          Semantics(
            label: l.traceInstruction,
            child: Container(
              key: const Key('traceArea'),
              width: side,
              height: side,
              decoration: BoxDecoration(
                  color: MkaColors.white, borderRadius: BorderRadius.circular(MkaRadii.xl), boxShadow: mkaShadow),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(MkaRadii.xl),
                child: GestureDetector(
                  onPanStart: (d) => setState(() {
                    _result = null;
                    _strokes.add([d.localPosition]);
                  }),
                  onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                  child: CustomPaint(
                    size: Size.square(side),
                    painter: _TracePainter(widget.glyph, side, _strokes),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: MkaSpace.m),
          SizedBox(
            height: 56,
            child: r == null
                ? null
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < r.stars; i++) const Star8(size: 28),
                    const SizedBox(width: MkaSpace.s),
                    Flexible(
                        child: Text(r.passed ? l.traceGreat : l.traceTryMore,
                            key: const Key('traceFeedback'), textAlign: TextAlign.center, style: t.titleMedium)),
                  ]),
          ),
          Wrap(alignment: WrapAlignment.center, spacing: MkaSpace.m, runSpacing: MkaSpace.s, children: [
            OutlinedButton.icon(
              key: const Key('traceReset'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(140, MkaSizes.minTouch)),
              onPressed: () => setState(() {
                _strokes.clear();
                _result = null;
              }),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.reset),
            ),
            FilledButton.icon(
              key: const Key('traceCheck'),
              onPressed: _strokes.isEmpty || _scorer == null ? null : _check,
              icon: const Icon(Icons.check_rounded),
              label: Text(l.check),
            ),
          ]),
        ]),
      );
    });
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.glyph, this.side, this.strokes) : _version = strokes.fold(0, (a, s) => a + s.length);
  final String glyph;
  final double side;
  final List<List<Offset>> strokes;
  final int _version;

  @override
  void paint(Canvas canvas, Size size) {
    final (tp, off) = layoutGlyph(glyph, side);
    // Faint guide letter.
    canvas.saveLayer(Offset.zero & size, Paint()..color = const Color(0x33000000));
    tp.paint(canvas, off);
    canvas.restore();
    final pen = Paint()
      ..color = MkaColors.emerald
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, pen.strokeWidth / 2, Paint()..color = pen.color);
      } else {
        canvas.drawPath(Path()..addPolygon(s, false), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => old._version != _version || old.side != side || old.glyph != glyph;
}

// ───────────────────────── Mini quiz ─────────────────────────

/// Injectable for deterministic tests.
final quizRandomProvider = Provider<Random>((_) => Random());

class LetterQuizScreen extends ConsumerWidget {
  const LetterQuizScreen({super.key, required this.letterId});
  final String letterId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        backgroundColor: MkaColors.lavender,
        appBar: moduleBar(context, AppLocalizations.of(context).quizIt, fallback: '/learn/arabic/letter/$letterId'),
        body: _LettersBody(builder: (letters) {
          final letter = letters.where((x) => x.id == letterId).firstOrNull;
          if (letter == null) return const Center(child: ComingSoonPanel());
          return _LetterQuiz(letter: letter, all: letters);
        }),
      );
}

class _LetterQuiz extends ConsumerStatefulWidget {
  const _LetterQuiz({required this.letter, required this.all});
  final ArabicLetter letter;
  final List<ArabicLetter> all;
  @override
  ConsumerState<_LetterQuiz> createState() => _LetterQuizState();
}

class _LetterQuizState extends ConsumerState<_LetterQuiz> {
  late List<LetterQuestion> _qs;
  int _i = 0;
  int _firstTry = 0;
  final Set<String> _wrong = {};
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _qs = buildLetterQuiz(widget.letter, widget.all, ref.read(quizRandomProvider));
    _i = 0;
    _firstTry = 0;
    _wrong.clear();
    _answered = false;
  }

  void _pick(ArabicLetter o) {
    if (_answered) return;
    setState(() {
      if (o.id == _qs[_i].answer.id) {
        _answered = true;
        if (_wrong.isEmpty) _firstTry++;
      } else {
        _wrong.add(o.id);
      }
    });
  }

  void _next() {
    setState(() {
      _i++;
      _wrong.clear();
      _answered = false;
    });
    if (_i == _qs.length) {
      final stars = quizStars(_firstTry, _qs.length);
      _record(ref, 'letter', widget.letter.id,
          stars > 0 ? ProgressStatus.completed : ProgressStatus.inProgress,
          stars: stars, score: _firstTry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    if (_i >= _qs.length) {
      final stars = quizStars(_firstTry, _qs.length);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MkaSpace.xl),
          child: Column(children: [
            const NoorKitten(size: 120),
            const SizedBox(height: MkaSpace.m),
            Text(stars > 0 ? l.quizCorrect : l.quizDone, key: const Key('quizResult'), style: t.headlineMedium),
            const SizedBox(height: MkaSpace.s),
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var s = 0; s < 3; s++)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Star8(size: 40, color: s < stars ? MkaColors.gold : MkaColors.white),
                ),
            ]),
            const SizedBox(height: MkaSpace.s),
            Text(l.quizScore(_firstTry, _qs.length), style: t.bodyLarge),
            const SizedBox(height: MkaSpace.xl),
            FilledButton(onPressed: () => setState(_start), child: Text(l.playAgain)),
            const SizedBox(height: MkaSpace.s),
            TextButton(onPressed: () => context.go('/learn/arabic'), child: Text(l.backToLetters)),
          ]),
        ),
      );
    }
    final q = _qs[_i];
    final prompt = switch (q.type) {
      LetterQuestionType.findLetter => l.quizFindLetter(letterName(context, q.answer)),
      LetterQuestionType.whichLetter => l.quizWhichLetter,
      LetterQuestionType.startsWith => l.quizStartsWith(q.answer.letter),
    };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
          Text(l.questionOf(_i + 1, _qs.length), textAlign: TextAlign.center, style: t.labelMedium),
          const SizedBox(height: MkaSpace.s),
          Text(prompt, key: const Key('quizPrompt'), textAlign: TextAlign.center, style: t.headlineSmall),
          if (q.type == LetterQuestionType.whichLetter)
            Center(child: Text(q.answer.letter, style: arabicStyle(110, color: MkaColors.forest))),
          const SizedBox(height: MkaSpace.l),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: MkaSpace.m,
            crossAxisSpacing: MkaSpace.m,
            childAspectRatio: 1.3,
            children: [
              for (final o in q.options)
                _OptionCard(
                  key: Key('opt_${o.id}'),
                  question: q,
                  option: o,
                  state: _answered && o.id == q.answer.id
                      ? _OptState.correct
                      : _wrong.contains(o.id)
                          ? _OptState.wrong
                          : _OptState.idle,
                  onTap: () => _pick(o),
                ),
            ],
          ),
          const SizedBox(height: MkaSpace.l),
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
        ]),
      ),
    );
  }
}

enum _OptState { idle, correct, wrong }

class _OptionCard extends StatelessWidget {
  const _OptionCard({super.key, required this.question, required this.option, required this.state, required this.onTap});
  final LetterQuestion question;
  final ArabicLetter option;
  final _OptState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ex = option.examples.firstOrNull;
    final (Widget child, String label) = switch (question.type) {
      LetterQuestionType.findLetter => (
          Text(option.letter, style: arabicStyle(56, color: MkaColors.forest)),
          option.letter
        ),
      LetterQuestionType.whichLetter => (
          Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(option.nameAr, style: arabicStyle(26)),
            Text(option.nameTranslit, style: t.titleMedium),
          ]),
          letterName(context, option)
        ),
      LetterQuestionType.startsWith => (
          Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (ex?.emoji != null) ExcludeSemantics(child: Text(ex!.emoji!, style: _emoji(30))),
            Text(ex?.word ?? option.letter, style: arabicStyle(26)),
          ]),
          ex?.word ?? option.letter
        ),
    };
    return Opacity(
      opacity: state == _OptState.wrong ? 0.45 : 1,
      child: MkaCard(
        color: state == _OptState.correct ? MkaColors.mint : MkaColors.white,
        onTap: onTap,
        semanticLabel: label,
        padding: const EdgeInsets.all(MkaSpace.s),
        child: Center(child: FittedBox(child: child)),
      ),
    );
  }
}
