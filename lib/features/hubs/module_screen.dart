import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog/modules.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';
import '../lessons/lesson_screens.dart';

/// Entry screen of a learning module. Modules whose reviewed content isn't built yet
/// show an honest "being prepared" panel; nothing is locked or paid.
class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.moduleId});
  final String moduleId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = moduleById(moduleId);
    return Scaffold(
      backgroundColor: m?.color ?? MkaColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(m?.label(l) ?? l.appTitle, style: Theme.of(context).textTheme.titleLarge),
        leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
      ),
      body: SafeArea(child: LessonListBody(moduleId: moduleId)),
    );
  }
}

class ComingSoonPanel extends StatelessWidget {
  const ComingSoonPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(MkaSpace.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(
            width: 170,
            height: 150,
            child: Stack(children: [
              PositionedDirectional(top: 0, end: 0, child: Crescent(size: 40)),
              Align(alignment: Alignment.bottomCenter, child: NoorKitten(size: 120, blink: 1)),
            ]),
          ),
          const SizedBox(height: MkaSpace.l),
          Text(l.comingSoonTitle, textAlign: TextAlign.center, style: t.headlineSmall),
          const SizedBox(height: MkaSpace.s),
          Text(l.comingSoonBody, textAlign: TextAlign.center, style: t.bodyLarge),
        ]),
      ),
    );
  }
}
