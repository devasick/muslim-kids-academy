import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog/modules.dart';
import '../../core/database/providers.dart';
import '../../core/router/app_router.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(activeProfileProvider).value;
    final stars = ref.watch(totalStarsProvider).value ?? 0;
    final lessons = ref.watch(completedLessonsProvider).value ?? 0;
    final cont = ref.watch(continueItemProvider).value;
    final daily = dailyModule(DateTime.now());
    final nick = profile?.nickname;

    return LayoutBuilder(builder: (context, c) {
      final cols = gridColumns(c.maxWidth);
      final wide = c.maxWidth >= MkaSizes.tabletBreakpoint;
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              greeting: nick == null ? l.greeting : l.greetingName(nick),
              prompt: l.mascotPrompt,
              avatarId: profile?.avatarId ?? 0,
              stars: stars,
              starsLabel: l.starsCount(stars),
              parentsLabel: l.parentsArea,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(MkaSpace.l, MkaSpace.l, MkaSpace.l, MkaSpace.xxl),
            sliver: SliverList.list(children: [
              _Flow(wide: wide, children: [
                _FeatureCard(
                  key: const Key('continueCard'),
                  color: MkaColors.gold,
                  title: cont == null ? l.startLearning : l.continueLearning,
                  body: cont == null ? l.startLearningBody : null,
                  art: const BookArt(width: 84),
                  onTap: () => context.go(
                      cont == null ? Routes.learn : continueRoute(cont.contentType, cont.contentId)),
                ),
                _FeatureCard(
                  key: const Key('dailyCard'),
                  color: daily.color,
                  title: l.dailyActivity,
                  body: daily.label(l),
                  art: SizedBox(width: 64, height: 64, child: Center(child: daily.glyph)),
                  onTap: () => context.go(daily.route),
                ),
              ]),
              const SizedBox(height: MkaSpace.l),
              _Flow(wide: wide, children: [
                if (moduleById('stories')!.available)
                  _FeatureCard(
                    key: const Key('storyCard'),
                    color: MkaColors.lavender,
                    title: l.featuredStory,
                    body: l.featuredStoryBody,
                    art: const LanternArt(height: 72),
                    onTap: () => context.go(Routes.stories),
                  ),
                MkaCard(
                  onTap: () => context.go(Routes.journey),
                  semanticLabel: '${l.yourProgress}: ${l.starsCount(stars)}, ${l.lessonsCount(lessons)}',
                  child: Row(children: [
                    const Icon(Icons.emoji_events_rounded, size: 44, color: MkaColors.gold),
                    const SizedBox(width: MkaSpace.m),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.yourProgress, style: t.titleMedium),
                        Text(l.starsCount(stars), style: t.bodyMedium),
                        Text(l.lessonsCount(lessons), style: t.bodyMedium),
                      ]),
                    ),
                  ]),
                ),
              ]),
              SectionTitle(l.exploreTitle),
              GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: MkaSpace.m,
                crossAxisSpacing: MkaSpace.m,
                childAspectRatio: tileAspect(cols),
                children: [
                  for (final m in kModules)
                    CategoryTile(
                      key: Key('cat_${m.id}'),
                      label: m.label(l),
                      color: m.color,
                      icon: m.glyph,
                      badge: m.available ? null : l.comingSoon,
                      onTap: () => context.go(m.route),
                    ),
                ],
              ),
            ]),
          ),
        ],
      );
    });
  }
}

/// Two cards side by side on tablets, stacked on phones.
class _Flow extends StatelessWidget {
  const _Flow({required this.wide, required this.children});
  final bool wide;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => wide
      ? IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: MkaSpace.l),
              Expanded(child: children[i]),
            ],
          ]),
        )
      : Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: MkaSpace.l),
            children[i],
          ],
        ]);
}

class _Header extends StatelessWidget {
  const _Header({
    required this.greeting,
    required this.prompt,
    required this.avatarId,
    required this.stars,
    required this.starsLabel,
    required this.parentsLabel,
  });
  final String greeting;
  final String prompt;
  final int avatarId;
  final int stars;
  final String starsLabel;
  final String parentsLabel;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(MkaRadii.xl)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [MkaColors.emerald, MkaColors.forest],
          ),
        ),
        child: Stack(children: [
          const Positioned.fill(child: GeometricPattern(opacity: 0.08)),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(MkaSpace.l, MkaSpace.s, MkaSpace.l, MkaSpace.xl),
              child: Column(children: [
                Row(children: [
                  AvatarBubble(avatarId: avatarId, size: 52),
                  const Spacer(),
                  StarPill(count: stars, label: starsLabel),
                  const SizedBox(width: MkaSpace.s),
                  IconButton(
                    key: const Key('parentsButton'),
                    tooltip: parentsLabel,
                    constraints: const BoxConstraints(minWidth: MkaSizes.minTouch, minHeight: MkaSizes.minTouch),
                    style: IconButton.styleFrom(backgroundColor: MkaColors.white.withValues(alpha: 0.18)),
                    onPressed: () => context.push(Routes.parentsGate),
                    icon: const Icon(Icons.lock_rounded, color: MkaColors.white),
                  ),
                ]),
                const SizedBox(height: MkaSpace.l),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(greeting, style: t.headlineSmall?.copyWith(color: MkaColors.white)),
                      const SizedBox(height: MkaSpace.s),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: MkaColors.white,
                          borderRadius: BorderRadius.circular(MkaRadii.md),
                        ),
                        child: Text(prompt, style: t.bodyLarge),
                      ),
                    ]),
                  ),
                  const SizedBox(width: MkaSpace.s),
                  Stack(clipBehavior: Clip.none, children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MkaColors.white.withValues(alpha: 0.22),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: const NoorKitten(size: 92),
                    ),
                    const PositionedDirectional(top: -6, end: -8, child: Crescent(size: 26)),
                  ]),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({super.key, required this.color, required this.title, this.body, required this.art, required this.onTap});
  final Color color;
  final String title;
  final String? body;
  final Widget art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return MkaCard(
      color: color,
      onTap: onTap,
      semanticLabel: body == null ? title : '$title. $body',
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.titleLarge),
            if (body != null) ...[
              const SizedBox(height: MkaSpace.xs),
              Text(body!, style: t.bodyMedium),
            ],
          ]),
        ),
        const SizedBox(width: MkaSpace.m),
        art,
        const SizedBox(width: MkaSpace.xs),
        const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: MkaColors.forest),
      ]),
    );
  }
}
