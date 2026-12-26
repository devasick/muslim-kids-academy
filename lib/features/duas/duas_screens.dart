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
import '../hubs/module_screen.dart';
import 'dua_audio.dart';
import 'duas.dart';

const kDuaType = 'dua';

/// Times a child says a dua in practice mode before it counts as learned.
const kPracticeTarget = 3;

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

TextStyle quranStyle(double size, {Color color = MkaColors.text}) =>
    TextStyle(fontFamily: 'AmiriQuran', fontSize: size, color: color, height: 2.0);

/// Quranic duas use the Uthmani script font; Hisn al-Muslim text uses Naskh.
TextStyle duaArabicStyle(Dua d, double size) =>
    d.quranic ? quranStyle(size, color: MkaColors.forest) : arabicStyle(size, color: MkaColors.forest).copyWith(height: 1.8);

class _DuasBody extends ConsumerWidget {
  const _DuasBody({required this.builder});
  final Widget Function(DuaBook) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(duasProvider).when(
        data: (b) => b.duas.isEmpty ? const Center(child: ComingSoonPanel()) : builder(b),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: ComingSoonPanel()),
      );
}

// ───────────────────────── List ─────────────────────────

class DuasScreen extends ConsumerWidget {
  const DuasScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final favs = ref.watch(favoritesOfTypeProvider(kDuaType)).value ?? const {};
    final progress = ref.watch(progressOfTypeProvider(kDuaType)).value ?? const {};
    return Scaffold(
      backgroundColor: MkaColors.lavender,
      appBar: moduleBar(context, l.catDuas),
      body: _DuasBody(builder: (book) {
        Widget tile(Dua d) => Padding(
              padding: const EdgeInsets.only(bottom: MkaSpace.s),
              child: _DuaTile(
                dua: d,
                favorite: favs.contains(d.id),
                learned: progress[d.id]?.status == ProgressStatus.completed,
              ),
            );
        final favDuas = book.duas.where((d) => favs.contains(d.id)).toList();
        return ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
          if (favDuas.isNotEmpty) ...[
            _Heading(l.myFavorites, icon: Icons.favorite_rounded),
            for (final d in favDuas) tile(d),
          ],
          for (final c in book.categories) ...[
            _Heading(_ar(context) ? c.ar : c.en),
            for (final d in book.inCategory(c.id)) tile(d),
          ],
        ]);
      }),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.icon});
  final String text;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: MkaSpace.m, bottom: MkaSpace.s),
        child: Semantics(
          header: true,
          child: Row(children: [
            if (icon != null) ...[Icon(icon, color: MkaColors.forest), const SizedBox(width: MkaSpace.xs)],
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
          ]),
        ),
      );
}

class _DuaTile extends StatelessWidget {
  const _DuaTile({required this.dua, required this.favorite, required this.learned});
  final Dua dua;
  final bool favorite;
  final bool learned;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final title = _ar(context) ? dua.titleAr : dua.titleEn;
    return MkaCard(
      key: Key('dua_${dua.id}'),
      padding: const EdgeInsets.symmetric(horizontal: MkaSpace.l, vertical: MkaSpace.m),
      semanticLabel: title,
      onTap: () => context.go('/learn/duas/${dua.id}'),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.titleMedium),
            const SizedBox(height: MkaSpace.xs),
            Text(dua.arabic,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: duaArabicStyle(dua, 18).copyWith(height: 1.6)),
          ]),
        ),
        if (learned) const Padding(padding: EdgeInsetsDirectional.only(start: 6), child: Star8(size: 20)),
        if (favorite)
          const Padding(
              padding: EdgeInsetsDirectional.only(start: 6),
              child: Icon(Icons.favorite_rounded, color: Color(0xFFD9466B), size: 22)),
      ]),
    );
  }
}

// ───────────────────────── Detail ─────────────────────────

class DuaDetailScreen extends ConsumerStatefulWidget {
  const DuaDetailScreen({super.key, required this.duaId});
  final String duaId;
  @override
  ConsumerState<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends ConsumerState<DuaDetailScreen> {
  bool _hidden = false;
  int _said = 0;
  bool _opened = false;

  Future<void> _record(ProgressStatus s, int stars) async {
    final p = ref.read(activeProfileIdProvider);
    if (p == null) return;
    await ref.read(databaseProvider).recordProgress(
        profileId: p, contentType: kDuaType, contentId: widget.duaId, status: s, stars: stars);
  }

  Future<void> _toggleFav() async {
    final p = ref.read(activeProfileIdProvider);
    if (p != null) await ref.read(databaseProvider).toggleFavorite(p, kDuaType, widget.duaId);
  }

  void _saidIt() {
    setState(() => _said++);
    if (_said == kPracticeTarget) _record(ProgressStatus.completed, 3);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final fav = (ref.watch(favoritesOfTypeProvider(kDuaType)).value ?? const {}).contains(widget.duaId);
    return Scaffold(
      backgroundColor: MkaColors.lavender,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l.catDuas, style: t.titleLarge),
        leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/learn/duas')),
        actions: [
          IconButton(
            key: const Key('favButton'),
            tooltip: fav ? l.removeFavorite : l.addFavorite,
            onPressed: _toggleFav,
            icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: fav ? const Color(0xFFD9466B) : MkaColors.forest),
          ),
        ],
      ),
      body: _DuasBody(builder: (book) {
        final d = book.byId(widget.duaId);
        if (d == null) return const Center(child: ComingSoonPanel());
        if (!_opened) {
          _opened = true;
          Future.microtask(() => _record(ProgressStatus.inProgress, 0));
        }
        final done = _said >= kPracticeTarget;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: const EdgeInsets.all(MkaSpace.l), children: [
              if (!d.review.approved) const DraftRibbon(),
              Text(_ar(context) ? d.titleAr : d.titleEn, style: t.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: MkaSpace.xs),
              Text(_ar(context) ? d.whenAr : d.whenEn, style: t.bodyLarge, textAlign: TextAlign.center),
              if (d.count > 1) ...[
                const SizedBox(height: MkaSpace.xs),
                Text(l.repeatTimes(d.count), style: t.titleMedium, textAlign: TextAlign.center),
              ],
              const SizedBox(height: MkaSpace.l),
              MkaCard(
                key: const Key('duaArabic'),
                semanticLabel: d.arabic,
                child: AnimatedOpacity(
                  duration: MkaMotion.fast,
                  opacity: _hidden ? 0.06 : 1,
                  child: Text(d.arabic,
                      textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: duaArabicStyle(d, 30)),
                ),
              ),
              const SizedBox(height: MkaSpace.m),
              if (d.audio != null) ...[
                Center(child: DuaAudioButton(asset: d.audio!)),
                const SizedBox(height: MkaSpace.m),
              ],
              if (!_hidden) ...[
                _Labeled(l.howToSay, d.translit, italic: true),
                if (!_ar(context)) _Labeled(l.meaning, d.english),
              ],
              _Labeled(l.sourceLabel, d.quranic ? '${l.fromQuran} ${d.source.ref}' : '${d.source.title}: ${d.source.ref}'),
              if (d.source.creditLines.isNotEmpty) _Credit(d.source.creditLines),
              if (d.audioSource != null) _Labeled(l.audioLabel, d.audioSource!.creditLines),
              const SizedBox(height: MkaSpace.m),
              // Practice: hide the words and say it from memory.
              MkaCard(
                color: MkaColors.cream,
                child: Column(children: [
                  Text(done ? l.learnedDua : l.practiceIntro(kPracticeTarget),
                      textAlign: TextAlign.center, style: t.titleMedium),
                  const SizedBox(height: MkaSpace.s),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < kPracticeTarget; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Opacity(opacity: i < _said ? 1 : 0.25, child: const Star8(size: 28)),
                      ),
                  ]),
                  const SizedBox(height: MkaSpace.s),
                  Wrap(alignment: WrapAlignment.center, spacing: MkaSpace.s, runSpacing: MkaSpace.s, children: [
                    OutlinedButton.icon(
                      key: const Key('hideButton'),
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(_hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                      label: Text(_hidden ? l.showWords : l.hideWords),
                    ),
                    FilledButton.icon(
                      key: const Key('saidItButton'),
                      onPressed: _saidIt,
                      icon: const Icon(Icons.record_voice_over_rounded),
                      label: Text(l.iSaidIt),
                    ),
                  ]),
                ]),
              ),
              // For parents and reviewers: the complete passage this dua is taken from.
              if (d.sourceAr != null) ...[
                const SizedBox(height: MkaSpace.m),
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: const Key('fullSource'),
                    title: Text(l.fullSourceText, style: t.titleSmall),
                    childrenPadding: const EdgeInsets.all(MkaSpace.m),
                    children: [
                      Text(d.sourceAr!, textDirection: TextDirection.rtl, style: duaArabicStyle(d, 20)),
                      const SizedBox(height: MkaSpace.s),
                      Text(d.sourceEn!, style: t.bodyMedium),
                    ],
                  ),
                ),
              ],
            ]),
          ),
        );
      }),
    );
  }
}

class _Credit extends StatelessWidget {
  const _Credit(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MkaSpace.m),
        child: Text(text, textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
      );
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.text, {this.italic = false});
  final String label;
  final String text;
  final bool italic;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: MkaSpace.m),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: t.labelLarge?.copyWith(color: MkaColors.textMuted)),
        const SizedBox(height: 2),
        Text(text,
            textDirection: TextDirection.ltr,
            style: t.bodyLarge?.copyWith(fontStyle: italic ? FontStyle.italic : null)),
      ]),
    );
  }
}

