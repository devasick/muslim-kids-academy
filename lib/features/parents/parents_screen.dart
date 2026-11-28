import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import 'language_picker.dart';

const kAppVersion = '1.0.0';

/// Phase 1 Parents Area: settings, about, licences, delete all data.
/// Profiles, reports and reminders arrive in Phase 4.
class ParentsScreen extends ConsumerWidget {
  const ParentsScreen({super.key});

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteAllData),
        content: Text(l.deleteAllDataConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('confirmDelete'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB3261E)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(databaseProvider).deleteAllData();
    await ref.read(settingsProvider.notifier).clearAll();
    if (context.mounted) context.go(Routes.onboarding);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l.parentsArea)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(MkaSpace.l),
            children: [
              SectionTitle(l.languageLabel),
              LanguagePicker(value: s.localeCode, onChanged: n.setLocale),
              SectionTitle(l.settingsTitle),
              MkaCard(
                padding: const EdgeInsets.symmetric(horizontal: MkaSpace.s, vertical: MkaSpace.xs),
                child: Column(children: [
                  SwitchListTile(
                      title: Text(l.narrationLabel), value: s.narration, onChanged: n.setNarration),
                  SwitchListTile(
                      title: Text(l.soundEffectsLabel), value: s.soundEffects, onChanged: n.setSoundEffects),
                  SwitchListTile(
                      key: const Key('reducedMotion'),
                      title: Text(l.reducedMotionLabel),
                      value: s.reducedMotion,
                      onChanged: n.setReducedMotion),
                  ListTile(
                    title: Text(l.textSizeLabel),
                    subtitle: Slider(
                      value: s.textScale,
                      min: 0.9,
                      max: 1.5,
                      divisions: 6,
                      label: '${(s.textScale * 100).round()}%',
                      onChanged: n.setTextScale,
                    ),
                  ),
                ]),
              ),
              SectionTitle(l.aboutLabel),
              MkaCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.appTitle, style: t.titleMedium),
                  Text(l.tagline, style: t.bodyMedium?.copyWith(color: MkaColors.textMuted)),
                  const SizedBox(height: MkaSpace.s),
                  Text(l.aboutBody, style: t.bodyMedium),
                  const SizedBox(height: MkaSpace.s),
                  Text(l.versionLabel(kAppVersion), style: t.labelMedium),
                ]),
              ),
              const SizedBox(height: MkaSpace.m),
              MkaCard(
                onTap: () => showLicensePage(
                    context: context, applicationName: l.appTitle, applicationVersion: kAppVersion),
                child: Row(children: [
                  const Icon(Icons.description_rounded, color: MkaColors.forest),
                  const SizedBox(width: MkaSpace.m),
                  Expanded(child: Text(l.licensesLabel, style: t.bodyLarge)),
                ]),
              ),
              const SizedBox(height: MkaSpace.xl),
              OutlinedButton.icon(
                key: const Key('deleteAll'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB3261E),
                  minimumSize: const Size.fromHeight(MkaSizes.minTouch),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MkaRadii.md)),
                ),
                onPressed: () => _deleteAll(context, ref),
                icon: const Icon(Icons.delete_forever_rounded),
                label: Text(l.deleteAllData),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
