import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog/modules.dart';
import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../arabic/arabic_screens.dart';
import '../duas/duas_screens.dart' show quranStyle;
import '../hubs/module_screen.dart';
import 'lessons.dart';
import 'text_quiz.dart';

const kLessonType = 'lesson';

/// Stories live under the Stories tab; every other lesson under Learn.
String lessonRoute(Lesson l) => l.module == 'stories' ? '/stories/${l.id}' : '/learn/${l.module}/lesson/${l.id}';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

TextStyle _emoji(double size) =>
    TextStyle(fontSize: size, fontFamilyFallback: const ['NotoColorEmoji', 'Apple Color Emoji']);

/// Lesson list of a learn module, or the "being prepared" panel when it has none yet.
class LessonListBody extends ConsumerWidget {
  const LessonListBody({super.key, required this.moduleId, this.embedded = false});
  final String moduleId;

  /// Inside another scroll view (a hub page): no own scrolling or padding.
  final bool embedded;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final progress = ref.watch(progressOfTypeProvider(kLessonType)).value ?? const {};
    return ref
        .watch(lessonsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Center(child: SingleChildScrollView(child: ComingSoonPanel())),
          data: (all) {
            final lessons = all.where((l) => l.module == moduleId).toList();
            if (lessons.isEmpty) return const Center(child: SingleChildScrollView(child: ComingSoonPanel()));
            final tiles = [
                for (final (i, lesson) in lessons.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MkaSpace.s),
                    child: MkaCard(
                      key: Key('lesson_${lesson.id}'),
                      padding: const EdgeInsets.symmetric(horizontal: MkaSpace.l, vertical: MkaSpace.m),
                      semanticLabel: lesson.title.of(_ar(context)),
                      onTap: () => context.go(lessonRoute(lesson)),
                      child: Row(
                        children: [
                          ExcludeSemantics(child: Text(lesson.emoji, style: _emoji(34))),
                          const SizedBox(width: MkaSpace.m),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!lesson.fiction)
                                  Text(AppLocalizations.of(context).lessonN(i + 1), style: t.labelMedium),
                                Text(lesson.title.of(_ar(context)), style: t.titleMedium),
                              ],
                            ),
                          ),
                          for (var s = 0; s < (progress[lesson.id]?.stars ?? 0).clamp(0, 3); s++) const Star8(size: 16),
                        ],
                      ),
                    ),
                  ),
            ];
            return embedded
                ? Column(children: tiles)
                : ListView(padding: const EdgeInsets.all(MkaSpace.l), children: tiles);
          },
        );
  }
}

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.moduleId, required this.lessonId});
  final String moduleId;
  final String lessonId;
  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  int _page = 0;
  bool _quiz = false;
  bool _opened = false;

  Future<void> _record(ProgressStatus s, {int stars = 0, int? score}) async {
    final p = ref.read(activeProfileIdProvider);
    if (p == null) return;
    await ref
        .read(databaseProvider)
        .recordProgress(
          profileId: p,
          contentType: kLessonType,
          contentId: widget.lessonId,
          status: s,
          stars: stars,
          score: score,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final moduleId =
        ref.watch(lessonsProvider).value?.where((x) => x.id == widget.lessonId).firstOrNull?.module ?? widget.moduleId;
    final m = moduleById(moduleId);
    final back = moduleId == 'stories' ? '/stories' : '/learn/$moduleId';
    return Scaffold(
      backgroundColor: m?.color ?? MkaColors.cream,
      appBar: moduleBar(context, m?.label(l) ?? l.appTitle, fallback: back),
      body: ref
          .watch(lessonsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => const Center(child: ComingSoonPanel()),
            data: (all) {
              final lesson = all.where((x) => x.id == widget.lessonId).firstOrNull;
              if (lesson == null) return const Center(child: ComingSoonPanel());
              if (!_opened) {
                _opened = true;
                Future.microtask(() => _record(ProgressStatus.inProgress));
              }
              final ar = _ar(context);
              if (_quiz) {
                return TextQuiz(
                  questions: [for (final q in lesson.quiz) q.of(ar)],
                  onFinished: (first, total, stars) => _record(
                    stars > 0 ? ProgressStatus.completed : ProgressStatus.inProgress,
                    stars: stars,
                    score: first,
                  ),
                  resultActions: [
                    TextButton(
                      key: const Key('backToLessons'),
                      onPressed: () => context.go(back),
                      child: Text(l.backToLessons),
                    ),
                  ],
                );
              }
              final page = lesson.pages[_page];
              final last = _page == lesson.pages.length - 1;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(MkaSpace.l),
                          children: [
                            if (!lesson.review.approved) const DraftRibbon(),
                            if (lesson.fiction)
                              Padding(
                                padding: const EdgeInsets.only(bottom: MkaSpace.s),
                                child: Text(l.storyFictionNote, textAlign: TextAlign.center, style: t.labelMedium),
                              ),
                            Text(lesson.title.of(ar), textAlign: TextAlign.center, style: t.titleMedium),
                            const SizedBox(height: MkaSpace.xs),
                            _Dots(count: lesson.pages.length, index: _page),
                            const SizedBox(height: MkaSpace.l),
                            MkaCard(
                              key: Key('page_$_page'),
                              child: Column(
                                children: [
                                  ExcludeSemantics(child: Text(page.emoji, style: _emoji(64))),
                                  const SizedBox(height: MkaSpace.s),
                                  Text(
                                    lesson.steps ? '${l.stepN(_page + 1)}: ${page.title.of(ar)}' : page.title.of(ar),
                                    textAlign: TextAlign.center,
                                    style: t.headlineSmall,
                                  ),
                                  const SizedBox(height: MkaSpace.m),
                                  Text(
                                    page.body.of(ar),
                                    textAlign: TextAlign.center,
                                    style: t.bodyLarge?.copyWith(fontSize: 20),
                                  ),
                                ],
                              ),
                            ),
                            if (page.quote case final q?) ...[const SizedBox(height: MkaSpace.m), _QuoteCard(q)],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(MkaSpace.l, 0, MkaSpace.l, MkaSpace.m),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: MkaSpace.s,
                            children: [
                              if (_page > 0)
                                OutlinedButton.icon(
                                  key: const Key('prevPage'),
                                  onPressed: () => setState(() => _page--),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  label: Text(l.previous),
                                )
                              else
                                const SizedBox(),
                              FilledButton.icon(
                                key: const Key('nextPage'),
                                onPressed: () => setState(() => last ? _quiz = true : _page++),
                                icon: Icon(last ? Icons.quiz_rounded : Icons.arrow_forward_rounded),
                                label: Text(last ? l.startQuiz : l.next),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count;
  final int index;
  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).questionOf(index + 1, count),
    child: Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: i == index ? 22 : 10,
            height: 10,
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: i <= index ? MkaColors.emerald : MkaColors.white,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
      ],
    ),
  );
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard(this.q);
  final Quote q;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return MkaCard(
      key: const Key('quote'),
      color: MkaColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            q.ar,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: q.quranic
                ? quranStyle(24, color: MkaColors.forest)
                : arabicStyle(24, color: MkaColors.forest).copyWith(height: 1.8),
          ),
          if (!_ar(context)) ...[
            const SizedBox(height: MkaSpace.xs),
            Text(
              '“${q.en}”',
              textAlign: TextAlign.center,
              style: t.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: MkaSpace.xs),
          Text(q.quranic ? '${l.fromQuran} ${q.ref}' : q.ref, textAlign: TextAlign.center, style: t.labelMedium),
          if (!_ar(context) || !q.quranic)
            Text(q.credit, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: t.bodySmall),
        ],
      ),
    );
  }
}
