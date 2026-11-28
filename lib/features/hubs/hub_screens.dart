import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog/modules.dart';
import '../../core/database/providers.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../lessons/lesson_screens.dart';

/// Shared scaffold for a tab root: pastel header with title and mascot.
class HubScaffold extends StatelessWidget {
  const HubScaffold({super.key, required this.title, required this.art, required this.child});
  final String title;
  final Widget art;
  final Widget child;
  @override
  Widget build(BuildContext context) => CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(MkaSpace.l, MkaSpace.l, MkaSpace.l, 0),
              child: Row(children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  ),
                ),
                art,
              ]),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(MkaSpace.l),
          sliver: SliverToBoxAdapter(child: child),
        ),
      ]);
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid(this.tab);
  final ModuleTab tab;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mods = kModules.where((m) => m.tab == tab).toList();
    return LayoutBuilder(
      builder: (context, c) => GridView.count(
        crossAxisCount: gridColumns(c.maxWidth),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: MkaSpace.m,
        crossAxisSpacing: MkaSpace.m,
        childAspectRatio: tileAspect(gridColumns(c.maxWidth)),
        children: [
          for (final m in mods)
            CategoryTile(
              key: Key('hub_${m.id}'),
              label: m.label(l),
              color: m.color,
              icon: m.glyph,
              badge: m.available ? null : l.comingSoon,
              onTap: () => context.go(m.route),
            ),
        ],
      ),
    );
  }
}

class LearnHubScreen extends StatelessWidget {
  const LearnHubScreen({super.key});
  @override
  Widget build(BuildContext context) => HubScaffold(
        title: AppLocalizations.of(context).learnHubTitle,
        art: const BookArt(width: 90),
        child: const _ModuleGrid(ModuleTab.learn),
      );
}

class PlayHubScreen extends StatelessWidget {
  const PlayHubScreen({super.key});
  @override
  Widget build(BuildContext context) => HubScaffold(
        title: AppLocalizations.of(context).playHubTitle,
        art: const NoorKitten(size: 72, avatarId: 1),
        child: const _ModuleGrid(ModuleTab.play),
      );
}

class StoriesHubScreen extends StatelessWidget {
  const StoriesHubScreen({super.key});
  @override
  Widget build(BuildContext context) => HubScaffold(
        title: AppLocalizations.of(context).storiesHubTitle,
        art: const LanternArt(height: 72),
        child: const LessonListBody(moduleId: 'stories', embedded: true),
      );
}

class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(activeProfileProvider).value;
    final stars = ref.watch(totalStarsProvider).value ?? 0;
    final lessons = ref.watch(completedLessonsProvider).value ?? 0;
    final badges = [
      l.badgeArabicExplorer,
      l.badgeQuranLearner,
      l.badgeDuaExplorer,
      l.badgeStoryExplorer,
      l.badgeLittleScholar,
      l.badgeKnowledgeStar,
      l.badgePuzzleMaster,
      l.badgeRamadanExplorer,
    ];
    return HubScaffold(
      title: l.journeyTitle,
      art: AvatarBubble(avatarId: profile?.avatarId ?? 0, size: 72),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MkaCard(
          color: MkaColors.mint,
          child: Row(children: [
            const Star8(size: 44),
            const SizedBox(width: MkaSpace.m),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.starsCount(stars), style: t.titleLarge),
                Text(l.lessonsCount(lessons), style: t.bodyLarge),
              ]),
            ),
          ]),
        ),
        SectionTitle(l.journeyBadges),
        Text(l.journeyBadgesBody, style: t.bodyMedium),
        const SizedBox(height: MkaSpace.m),
        LayoutBuilder(
          builder: (context, c) => GridView.count(
            crossAxisCount: gridColumns(c.maxWidth) + 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: MkaSpace.m,
            crossAxisSpacing: MkaSpace.m,
            childAspectRatio: 0.8,
            children: [
              for (final b in badges)
                Semantics(
                  label: '$b, ${l.badgeNotYet}',
                  excludeSemantics: true,
                  child: Column(children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(color: MkaColors.white, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Star8(size: 36, color: MkaColors.gold.withValues(alpha: 0.35)),
                    ),
                    const SizedBox(height: MkaSpace.xs),
                    Flexible(
                      child: Text(b,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelMedium),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
