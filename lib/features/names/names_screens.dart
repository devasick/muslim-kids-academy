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
import '../quran/quran.dart' show arabicDigits;
import 'names.dart';

const kNameType = 'name';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

class _NamesBody extends ConsumerWidget {
  const _NamesBody({required this.builder});
  final Widget Function(List<AllahName>) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(namesProvider)
      .when(
        data: (n) => n.isEmpty ? const Center(child: ComingSoonPanel()) : builder(n),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: ComingSoonPanel()),
      );
}

class NamesScreen extends ConsumerWidget {
  const NamesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final progress = ref.watch(progressOfTypeProvider(kNameType)).value ?? const {};
    return Scaffold(
      backgroundColor: MkaColors.lavender,
      appBar: moduleBar(context, l.catNames),
      body: _NamesBody(
        builder: (names) => LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 900
                ? 5
                : c.maxWidth >= 600
                ? 4
                : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(MkaSpace.l),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: MkaSpace.m,
                crossAxisSpacing: MkaSpace.m,
                childAspectRatio: 1.05,
              ),
              itemCount: names.length,
              itemBuilder: (context, i) {
                final n = names[i];
                final learned = progress['${n.n}']?.status == ProgressStatus.completed;
                return MkaCard(
                  key: Key('name_${n.n}'),
                  padding: const EdgeInsets.all(MkaSpace.s),
                  color: learned ? MkaColors.mint : MkaColors.white,
                  semanticLabel: _ar(context) ? n.name : '${n.translit}, ${n.meaningEn}',
                  onTap: () => context.go('/learn/names/${n.n}'),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_ar(context) ? arabicDigits(n.n) : '${n.n}', style: t.labelMedium),
                      Flexible(
                        child: FittedBox(
                          child: Text(
                            n.name,
                            textDirection: TextDirection.rtl,
                            style: arabicStyle(30, color: MkaColors.forest),
                          ),
                        ),
                      ),
                      if (!_ar(context)) ...[
                        Text(n.translit, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
                        Text(
                          n.meaningEn,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: t.bodySmall,
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class NameDetailScreen extends ConsumerWidget {
  const NameDetailScreen({super.key, required this.number});
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final learned = ref.watch(progressOfTypeProvider(kNameType)).value?['$number']?.status == ProgressStatus.completed;
    return Scaffold(
      backgroundColor: MkaColors.lavender,
      appBar: moduleBar(context, l.catNames, fallback: '/learn/names'),
      body: _NamesBody(
        builder: (names) {
          final i = names.indexWhere((n) => n.n == number);
          if (i < 0) return const Center(child: ComingSoonPanel());
          final n = names[i];
          Future<void> learn() async {
            final p = ref.read(activeProfileIdProvider);
            if (p == null) return;
            await ref
                .read(databaseProvider)
                .recordProgress(
                  profileId: p,
                  contentType: kNameType,
                  contentId: '$number',
                  status: ProgressStatus.completed,
                  stars: 1,
                );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(MkaSpace.l),
                children: [
                  if (!n.review.approved) const DraftRibbon(),
                  MkaCard(
                    child: Column(
                      children: [
                        Text(l.nameNumber(n.n), style: t.titleMedium),
                        const SizedBox(height: MkaSpace.s),
                        Text(
                          n.name,
                          textDirection: TextDirection.rtl,
                          style: arabicStyle(60, color: MkaColors.forest),
                        ),
                        Text(n.translit, style: t.headlineSmall, textDirection: TextDirection.ltr),
                        if (!_ar(context)) ...[
                          const SizedBox(height: MkaSpace.xs),
                          Text(
                            n.meaningEn,
                            textAlign: TextAlign.center,
                            style: t.titleLarge?.copyWith(color: MkaColors.emerald),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: MkaSpace.m),
                  if (n.quranRefs.isNotEmpty)
                    Text(
                      '${l.inTheQuran}: ${n.quranRefs.join(' · ')}',
                      textAlign: TextAlign.center,
                      style: t.bodyLarge,
                    ),
                  const SizedBox(height: MkaSpace.l),
                  Center(
                    child: learned
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Star8(size: 26),
                              const SizedBox(width: MkaSpace.s),
                              Flexible(child: Text(l.nameLearned, style: t.titleMedium)),
                            ],
                          )
                        : FilledButton.icon(
                            key: const Key('learnedName'),
                            onPressed: learn,
                            icon: const Icon(Icons.check_circle_rounded),
                            label: Text(l.iLearnedIt),
                          ),
                  ),
                  const SizedBox(height: MkaSpace.l),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: MkaSpace.s,
                      children: [
                        if (i > 0)
                          OutlinedButton.icon(
                            key: const Key('prevName'),
                            onPressed: () => context.go('/learn/names/${names[i - 1].n}'),
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(l.previous),
                          )
                        else
                          const SizedBox(),
                        if (i < names.length - 1)
                          FilledButton.icon(
                            key: const Key('nextName'),
                            onPressed: () => context.go('/learn/names/${names[i + 1].n}'),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(l.next),
                          ),
                      ],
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
