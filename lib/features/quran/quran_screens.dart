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
import '../duas/duas_screens.dart' show quranStyle;
import '../hubs/module_screen.dart';
import 'quran.dart';

const kSurahType = 'surah';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

class _QuranBody extends ConsumerWidget {
  const _QuranBody({required this.builder});
  final Widget Function(QuranBook) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(quranProvider).when(
        data: (b) => b.surahs.isEmpty ? const Center(child: ComingSoonPanel()) : builder(b),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: ComingSoonPanel()),
      );
}

class QuranScreen extends ConsumerWidget {
  const QuranScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final progress = ref.watch(progressOfTypeProvider(kSurahType)).value ?? const {};
    final favs = ref.watch(favoritesOfTypeProvider(kSurahType)).value ?? const {};
    return Scaffold(
      backgroundColor: MkaColors.sky,
      appBar: moduleBar(context, l.catQuran),
      body: _QuranBody(
        builder: (book) => ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
          for (final s in book.surahs)
            Padding(
              padding: const EdgeInsets.only(bottom: MkaSpace.s),
              child: MkaCard(
                key: Key('surah_${s.number}'),
                padding: const EdgeInsets.symmetric(horizontal: MkaSpace.l, vertical: MkaSpace.m),
                semanticLabel: _ar(context) ? s.nameAr : '${s.nameTranslit}, ${s.nameEn}',
                onTap: () => context.go('/learn/quran/${s.number}'),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: MkaColors.mint, shape: BoxShape.circle),
                    child: Text('${s.number}', style: t.titleMedium),
                  ),
                  const SizedBox(width: MkaSpace.m),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_ar(context) ? 'سورة ${s.nameAr}' : s.nameTranslit, style: t.titleMedium),
                      Text(_ar(context) ? l.versesCount(s.verses.length) : '${s.nameEn} · ${l.versesCount(s.verses.length)}',
                          style: t.bodyMedium),
                    ]),
                  ),
                  if (favs.contains('${s.number}'))
                    const Icon(Icons.favorite_rounded, color: Color(0xFFD9466B), size: 20),
                  if (progress['${s.number}']?.status == ProgressStatus.completed)
                    const Padding(padding: EdgeInsetsDirectional.only(start: 6), child: Star8(size: 20)),
                  const SizedBox(width: MkaSpace.s),
                  Text(s.nameAr, textDirection: TextDirection.rtl, style: quranStyle(24, color: MkaColors.forest).copyWith(height: 1.4)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

class SurahScreen extends ConsumerStatefulWidget {
  const SurahScreen({super.key, required this.number});
  final int number;
  @override
  ConsumerState<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends ConsumerState<SurahScreen> {
  bool _translation = true;
  bool _translit = false;
  bool _memorize = false;
  final _revealed = <int>{};
  bool _opened = false;

  String get _id => '${widget.number}';

  Future<void> _record(ProgressStatus s, int stars) async {
    final p = ref.read(activeProfileIdProvider);
    if (p == null) return;
    await ref.read(databaseProvider).recordProgress(
        profileId: p, contentType: kSurahType, contentId: _id, status: s, stars: stars);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final fav = (ref.watch(favoritesOfTypeProvider(kSurahType)).value ?? const {}).contains(_id);
    final done = ref.watch(progressOfTypeProvider(kSurahType)).value?[_id]?.status == ProgressStatus.completed;
    return Scaffold(
      backgroundColor: MkaColors.sky,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l.catQuran, style: t.titleLarge),
        leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/learn/quran')),
        actions: [
          IconButton(
            key: const Key('favButton'),
            tooltip: fav ? l.removeFavorite : l.addFavorite,
            onPressed: () async {
              final p = ref.read(activeProfileIdProvider);
              if (p != null) await ref.read(databaseProvider).toggleFavorite(p, kSurahType, _id);
            },
            icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: fav ? const Color(0xFFD9466B) : MkaColors.forest),
          ),
        ],
      ),
      body: _QuranBody(builder: (book) {
        final s = book.byNumber(widget.number);
        if (s == null) return const Center(child: ComingSoonPanel());
        if (!_opened) {
          _opened = true;
          Future.microtask(() => _record(ProgressStatus.inProgress, 0));
        }
        Widget verseCard(Verse v, {bool header = false}) {
          final hidden = _memorize && !header && !_revealed.contains(v.n);
          return Padding(
            padding: const EdgeInsets.only(bottom: MkaSpace.s),
            child: MkaCard(
              key: header ? const Key('bismillah') : Key('verse_${v.n}'),
              color: header ? MkaColors.cream : MkaColors.white,
              semanticLabel: hidden ? l.tapToReveal : null,
              onTap: _memorize && !header
                  ? () => setState(() => _revealed.contains(v.n) ? _revealed.remove(v.n) : _revealed.add(v.n))
                  : null,
              child: hidden
                  ? SizedBox(
                      height: 56,
                      child: Center(
                          child: Text('${l.verseN(v.n)} · ${l.tapToReveal}', style: t.titleMedium)))
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(header ? v.text : '${v.text} ﴿${arabicDigits(v.n)}﴾',
                          textAlign: header ? TextAlign.center : TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: quranStyle(28, color: MkaColors.forest)),
                      if (_translit) ...[
                        const SizedBox(height: MkaSpace.xs),
                        Text(v.translit,
                            textDirection: TextDirection.ltr,
                            style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                      ],
                      if (_translation && !_ar(context)) ...[
                        const SizedBox(height: MkaSpace.xs),
                        Text(header ? v.translation : '${v.n}. ${v.translation}', style: t.bodyLarge),
                      ],
                    ]),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
              if (!s.review.approved) const DraftRibbon(),
              Text('سورة ${s.nameAr}',
                  textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: quranStyle(34, color: MkaColors.forest)),
              if (!_ar(context))
                Text('${s.nameTranslit} · ${s.nameEn}', textAlign: TextAlign.center, style: t.titleMedium),
              Text(l.versesCount(s.verses.length), textAlign: TextAlign.center, style: t.bodyMedium),
              const SizedBox(height: MkaSpace.m),
              Wrap(alignment: WrapAlignment.center, spacing: MkaSpace.s, runSpacing: MkaSpace.s, children: [
                if (!_ar(context))
                  FilterChip(
                    key: const Key('toggleTranslation'),
                    label: Text(l.meaning),
                    selected: _translation,
                    onSelected: (v) => setState(() => _translation = v),
                  ),
                FilterChip(
                  key: const Key('toggleTranslit'),
                  label: Text(l.howToSay),
                  selected: _translit,
                  onSelected: (v) => setState(() => _translit = v),
                ),
                FilterChip(
                  key: const Key('toggleMemorize'),
                  label: Text(l.memorizeMode),
                  selected: _memorize,
                  onSelected: (v) => setState(() {
                    _memorize = v;
                    _revealed.clear();
                  }),
                ),
              ]),
              if (_memorize) ...[
                const SizedBox(height: MkaSpace.s),
                Text(l.memorizeHelp, textAlign: TextAlign.center, style: t.bodyMedium),
              ],
              const SizedBox(height: MkaSpace.m),
              if (s.bismillahHeader) verseCard(book.bismillah, header: true),
              for (final v in s.verses) verseCard(v),
              const SizedBox(height: MkaSpace.m),
              Center(
                child: done
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        const Star8(size: 28),
                        const SizedBox(width: MkaSpace.s),
                        Flexible(child: Text(l.surahLearned, style: t.titleMedium)),
                      ])
                    : FilledButton.icon(
                        key: const Key('recitedButton'),
                        onPressed: () => _record(ProgressStatus.completed, 3),
                        icon: const Icon(Icons.check_circle_rounded),
                        label: Text(l.iRecitedIt),
                      ),
              ),
              if (_translation && !_ar(context))
                ExpansionTile(
                  key: const Key('translationNotes'),
                  shape: const Border(),
                  title: Text(l.translationNotes, style: t.titleSmall),
                  childrenPadding: const EdgeInsets.all(MkaSpace.m),
                  children: [
                    for (final v in [if (s.bismillahHeader) book.bismillah, ...s.verses])
                      if (v.notes != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: MkaSpace.s),
                          child: Text(v.notes!, style: t.bodyMedium),
                        ),
                  ],
                ),
              const SizedBox(height: MkaSpace.m),
              Text(l.quranSourceNote, textAlign: TextAlign.center, style: t.bodySmall),
              if (book.translationSource != null)
                Text('${l.meaning}: ${book.translationSource!.creditLines}',
                    textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: t.bodySmall),
            ]),
          ),
        );
      }),
    );
  }
}
