import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../arabic/arabic_screens.dart';
import '../arabic/letters.dart';
import '../hubs/module_screen.dart';
import '../lessons/lessons.dart';

const kGameType = 'game';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
TextStyle _emoji(double size) => TextStyle(fontSize: size, fontFamilyFallback: const ['NotoColorEmoji', 'Apple Color Emoji']);

Future<void> _recordGame(WidgetRef ref, String id, int stars) async {
  final p = ref.read(activeProfileIdProvider);
  if (p == null) return;
  await ref.read(databaseProvider).recordProgress(
      profileId: p, contentType: kGameType, contentId: id, status: ProgressStatus.completed, stars: stars);
}

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final progress = ref.watch(progressOfTypeProvider(kGameType)).value ?? const {};
    final games = [
      ('memory', '🃏', l.gameMemory, l.gameMemoryBody),
      ('wudu-order', '💧', l.gameWuduOrder, l.gameOrderBody),
      ('salah-order', '🕌', l.gameSalahOrder, l.gameOrderBody),
    ];
    return Scaffold(
      backgroundColor: MkaColors.mint,
      appBar: moduleBar(context, l.catGames, fallback: '/play'),
      body: ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
        for (final (id, emoji, title, body) in games)
          Padding(
            padding: const EdgeInsets.only(bottom: MkaSpace.m),
            child: MkaCard(
              key: Key('game_$id'),
              semanticLabel: '$title. $body',
              onTap: () => context.go('/play/games/$id'),
              child: Row(children: [
                ExcludeSemantics(child: Text(emoji, style: _emoji(40))),
                const SizedBox(width: MkaSpace.m),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: t.titleLarge),
                    Text(body, style: t.bodyMedium),
                  ]),
                ),
                for (var s = 0; s < (progress[id]?.stars ?? 0).clamp(0, 3); s++) const Star8(size: 16),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _WinPanel extends StatelessWidget {
  const _WinPanel({required this.stars, required this.detail, required this.onAgain});
  final int stars;
  final String detail;
  final VoidCallback onAgain;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MkaSpace.xl),
        child: Column(children: [
          const NoorKitten(size: 120),
          const SizedBox(height: MkaSpace.m),
          Text(l.quizCorrect, key: const Key('gameWon'), style: t.headlineMedium),
          const SizedBox(height: MkaSpace.s),
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var s = 0; s < 3; s++)
              Padding(
                padding: const EdgeInsets.all(4),
                child: Star8(size: 40, color: s < stars ? MkaColors.gold : MkaColors.white),
              ),
          ]),
          const SizedBox(height: MkaSpace.s),
          Text(detail, textAlign: TextAlign.center, style: t.bodyLarge),
          const SizedBox(height: MkaSpace.xl),
          FilledButton(key: const Key('playAgain'), onPressed: onAgain, child: Text(l.playAgain)),
          TextButton(onPressed: () => context.go('/play/games'), child: Text(l.backToGames)),
        ]),
      ),
    );
  }
}

// ───────────────────────── Memory match ─────────────────────────

/// Pairs left: letter, right: its name. Stars by number of turns.
int memoryStars(int turns, int pairs) => turns <= pairs + 2 ? 3 : turns <= pairs * 2 ? 2 : 1;

class MemoryGameScreen extends ConsumerStatefulWidget {
  const MemoryGameScreen({super.key});
  @override
  ConsumerState<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryCard {
  _MemoryCard(this.pair, this.isName);
  final int pair;
  final bool isName;
}

class _MemoryGameScreenState extends ConsumerState<MemoryGameScreen> {
  static const pairs = 6;
  List<ArabicLetter> _letters = const [];
  List<_MemoryCard> _cards = const [];
  final Set<int> _matched = {};
  final List<int> _open = [];
  int _turns = 0;
  bool _busy = false;

  void _deal(List<ArabicLetter> all) {
    final rnd = ref.read(quizRandomProvider);
    _letters = (List.of(all)..shuffle(rnd)).take(pairs).toList();
    _cards = [for (var i = 0; i < _letters.length; i++) ...[_MemoryCard(i, false), _MemoryCard(i, true)]]..shuffle(rnd);
    _matched.clear();
    _open.clear();
    _turns = 0;
    _busy = false;
  }

  Future<void> _flip(int i) async {
    if (_busy || _open.contains(i) || _matched.contains(_cards[i].pair)) return;
    setState(() => _open.add(i));
    if (_open.length < 2) return;
    _turns++;
    final a = _cards[_open[0]], b = _cards[_open[1]];
    if (a.pair == b.pair) {
      setState(() {
        _matched.add(a.pair);
        _open.clear();
      });
      if (_matched.length == _letters.length) _recordGame(ref, 'memory', memoryStars(_turns, _letters.length));
    } else {
      _busy = true;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _open.clear();
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: MkaColors.mint,
      appBar: moduleBar(context, l.gameMemory, fallback: '/play/games'),
      body: ref.watch(lettersProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => const Center(child: ComingSoonPanel()),
            data: (all) {
              if (all.length < pairs) return const Center(child: ComingSoonPanel());
              if (_cards.isEmpty) _deal(all);
              if (_matched.length == _letters.length) {
                return _WinPanel(
                    stars: memoryStars(_turns, _letters.length),
                    detail: l.turnsUsed(_turns),
                    onAgain: () => setState(() => _deal(all)));
              }
              return LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth >= 600 ? 4 : 3;
                return ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
                  Text(l.gameMemoryBody, textAlign: TextAlign.center, style: t.titleMedium),
                  const SizedBox(height: MkaSpace.m),
                  GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: MkaSpace.s,
                    crossAxisSpacing: MkaSpace.s,
                    children: [
                      for (var i = 0; i < _cards.length; i++) _cardTile(context, i),
                    ],
                  ),
                ]);
              });
            },
          ),
    );
  }

  Widget _cardTile(BuildContext context, int i) {
    final card = _cards[i];
    final letter = _letters[card.pair];
    final faceUp = _open.contains(i) || _matched.contains(card.pair);
    final label = card.isName ? letterName(context, letter) : letter.letter;
    return MkaCard(
      key: Key('mem_$i'),
      padding: const EdgeInsets.all(MkaSpace.xs),
      color: _matched.contains(card.pair) ? MkaColors.gold : (faceUp ? MkaColors.white : MkaColors.emerald),
      semanticLabel: faceUp ? label : AppLocalizations.of(context).hiddenCard,
      onTap: () => _flip(i),
      child: Center(
        child: faceUp
            ? FittedBox(
                child: Text(label,
                    style: card.isName
                        ? Theme.of(context).textTheme.titleLarge
                        : arabicStyle(44, color: MkaColors.forest)))
            : const Star8(size: 36, color: MkaColors.white),
      ),
    );
  }
}

// ───────────────────────── Put the steps in order ─────────────────────────

class OrderGameScreen extends ConsumerStatefulWidget {
  const OrderGameScreen({super.key, required this.gameId, required this.lessonId});
  final String gameId;
  final String lessonId;
  @override
  ConsumerState<OrderGameScreen> createState() => _OrderGameScreenState();
}

class _OrderGameScreenState extends ConsumerState<OrderGameScreen> {
  List<int>? _shuffled;
  int _done = 0;
  int _mistakes = 0;
  int? _wrong;

  void _reset(int n) {
    _shuffled = List.generate(n, (i) => i)..shuffle(ref.read(quizRandomProvider));
    _done = 0;
    _mistakes = 0;
    _wrong = null;
  }

  void _tap(int step, int total) {
    if (step < _done) return;
    setState(() {
      if (step == _done) {
        _done++;
        _wrong = null;
        if (_done == total) _recordGame(ref, widget.gameId, _stars);
      } else {
        _mistakes++;
        _wrong = step;
      }
    });
  }

  int get _stars => _mistakes == 0 ? 3 : _mistakes <= 2 ? 2 : 1;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final ar = _ar(context);
    return Scaffold(
      backgroundColor: MkaColors.sky,
      appBar: moduleBar(context, widget.gameId == 'wudu-order' ? l.gameWuduOrder : l.gameSalahOrder,
          fallback: '/play/games'),
      body: ref.watch(lessonsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => const Center(child: ComingSoonPanel()),
            data: (lessons) {
              final lesson = lessons.where((x) => x.id == widget.lessonId).firstOrNull;
              if (lesson == null) return const Center(child: ComingSoonPanel());
              final steps = lesson.pages;
              if (_shuffled == null) _reset(steps.length);
              if (_done == steps.length) {
                return _WinPanel(
                    stars: _stars, detail: l.mistakesMade(_mistakes), onAgain: () => setState(() => _reset(steps.length)));
              }
              return ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
                Text(l.gameOrderBody, textAlign: TextAlign.center, style: t.titleMedium),
                const SizedBox(height: MkaSpace.xs),
                Text(l.stepOf(_done + 1, steps.length), textAlign: TextAlign.center, style: t.labelMedium),
                const SizedBox(height: MkaSpace.m),
                for (var k = 0; k < _done; k++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MkaSpace.xs),
                    child: Row(children: [
                      const Icon(Icons.check_circle_rounded, color: MkaColors.emerald),
                      const SizedBox(width: MkaSpace.s),
                      Expanded(child: Text('${k + 1}. ${steps[k].title.of(ar)}', style: t.bodyLarge)),
                    ]),
                  ),
                const SizedBox(height: MkaSpace.s),
                SizedBox(
                  height: 36,
                  child: Center(
                      child: Text(_wrong != null ? l.quizTryAgain : '', key: const Key('orderFeedback'), style: t.titleLarge)),
                ),
                for (final s in _shuffled!.where((s) => s >= _done))
                  Padding(
                    padding: const EdgeInsets.only(bottom: MkaSpace.s),
                    child: Opacity(
                      opacity: _wrong == s ? 0.5 : 1,
                      child: MkaCard(
                        key: Key('step_$s'),
                        padding: const EdgeInsets.symmetric(horizontal: MkaSpace.l, vertical: MkaSpace.m),
                        semanticLabel: steps[s].title.of(ar),
                        onTap: () => _tap(s, steps.length),
                        child: Row(children: [
                          ExcludeSemantics(child: Text(steps[s].emoji, style: _emoji(30))),
                          const SizedBox(width: MkaSpace.m),
                          Expanded(child: Text(steps[s].title.of(ar), style: t.titleMedium)),
                        ]),
                      ),
                    ),
                  ),
              ]);
            },
          ),
    );
  }
}
