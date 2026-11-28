import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../design_system/widgets/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../parents/language_picker.dart';

/// Parent-facing setup: age group, language, optional nickname, avatar, audio.
/// Stores everything locally; asks for no real name, email, photo or birth date.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});
  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _nick = TextEditingController();
  AgeGroup _age = AgeGroup.age4to6;
  int _avatar = 0;
  bool _saving = false;

  @override
  void dispose() {
    _nick.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final id = await ref
        .read(databaseProvider)
        .createProfile(nickname: _nick.text, avatarId: _avatar, ageGroup: _age);
    await ref.read(settingsProvider.notifier).completeOnboarding(profileId: id);
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final ages = {
      AgeGroup.age4to6: l.ageGroup46,
      AgeGroup.age7to9: l.ageGroup79,
      AgeGroup.age10to12: l.ageGroup1012,
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(MkaSpace.xl),
              children: [
                Row(children: [
                  const NoorKitten(size: 72),
                  const SizedBox(width: MkaSpace.m),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Semantics(header: true, child: Text(l.setupTitle, style: t.headlineSmall)),
                      Text(l.setupSubtitle, style: t.bodyMedium?.copyWith(color: MkaColors.textMuted)),
                    ]),
                  ),
                ]),
                SectionTitle(l.ageGroupLabel),
                Wrap(
                  spacing: MkaSpace.s,
                  runSpacing: MkaSpace.s,
                  children: [
                    for (final e in ages.entries)
                      _ChoiceChip(
                        label: e.value,
                        selected: _age == e.key,
                        onTap: () => setState(() => _age = e.key),
                      ),
                  ],
                ),
                SectionTitle(l.languageLabel),
                LanguagePicker(
                  value: settings.localeCode,
                  onChanged: n.setLocale,
                ),
                SectionTitle(l.nicknameLabel),
                TextField(
                  key: const Key('nickname'),
                  controller: _nick,
                  maxLength: 20,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(hintText: l.nicknameHint, helperText: l.nicknamePrivacy),
                ),
                SectionTitle(l.avatarLabel),
                Wrap(
                  spacing: MkaSpace.m,
                  runSpacing: MkaSpace.m,
                  children: [
                    for (var i = 0; i < NoorPalette.all.length; i++)
                      Semantics(
                        button: true,
                        selected: _avatar == i,
                        label: l.avatarName(i + 1),
                        excludeSemantics: true,
                        child: GestureDetector(
                          onTap: () => setState(() => _avatar = i),
                          child: AvatarBubble(avatarId: i, size: 72, selected: _avatar == i),
                        ),
                      ),
                  ],
                ),
                SectionTitle(l.audioLabel),
                MkaCard(
                  padding: const EdgeInsets.symmetric(horizontal: MkaSpace.s),
                  child: Column(children: [
                    SwitchListTile(
                      title: Text(l.narrationLabel, style: t.bodyLarge),
                      value: settings.narration,
                      onChanged: n.setNarration,
                    ),
                    SwitchListTile(
                      title: Text(l.soundEffectsLabel, style: t.bodyLarge),
                      value: settings.soundEffects,
                      onChanged: n.setSoundEffects,
                    ),
                  ]),
                ),
                const SizedBox(height: MkaSpace.xxl),
                FilledButton(
                  key: const Key('finishSetup'),
                  onPressed: _saving ? null : _finish,
                  child: Text(l.letsBegin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? MkaColors.emerald : MkaColors.white,
          borderRadius: BorderRadius.circular(MkaRadii.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(MkaRadii.md),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: MkaSizes.minTouch, minWidth: 120),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: MkaSpace.l),
              child: Text(label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: selected ? MkaColors.white : MkaColors.text)),
            ),
          ),
        ),
      );
}
