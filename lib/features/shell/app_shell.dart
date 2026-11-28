import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Persistent child-friendly bottom navigation with five sections.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (Icons.home_rounded, l.navHome),
      (Icons.school_rounded, l.navLearn),
      (Icons.extension_rounded, l.navPlay),
      (Icons.auto_stories_rounded, l.navStories),
      (Icons.emoji_events_rounded, l.navJourney),
    ];
    return PopScope(
      // Back on a non-home tab returns to Home instead of leaving the app.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(MkaSpace.m, 0, MkaSpace.m, MkaSpace.s),
          child: Container(
            height: 76,
            decoration: BoxDecoration(
              color: MkaColors.white,
              borderRadius: BorderRadius.circular(MkaRadii.xl),
              boxShadow: mkaShadow,
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: items[i].$1,
                      label: items[i].$2,
                      selected: shell.currentIndex == i,
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : MkaMotion.fast;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(MkaRadii.lg),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: duration,
              curve: MkaMotion.curve,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? MkaColors.emerald : Colors.transparent,
                borderRadius: BorderRadius.circular(MkaRadii.sm),
              ),
              child: Icon(icon, size: 28, color: selected ? MkaColors.white : MkaColors.textMuted),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      color: selected ? MkaColors.forest : MkaColors.textMuted,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
