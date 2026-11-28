import 'package:cupertino_ui/cupertino_ui.dart' as cupertino show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/settings/app_settings.dart';
import 'design_system/theme.dart';
import 'l10n/gen/app_localizations.dart';

class MuslimKidsAcademyApp extends ConsumerWidget {
  const MuslimKidsAcademyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    final override = settings.localeCode == null ? null : Locale(settings.localeCode!);
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: override,
      supportedLocales: AppLocalizations.supportedLocales,
      // Explicit list: the generated default still points at the legacy material delegates.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        cupertino.GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      // Device language when supported, otherwise English.
      localeResolutionCallback: (device, supported) {
        for (final l in supported) {
          if (l.languageCode == device?.languageCode) return l;
        }
        return const Locale('en');
      },
      theme: buildMkaTheme(arabic: false),
      builder: (context, child) {
        final arabic = Localizations.localeOf(context).languageCode == 'ar';
        final mq = MediaQuery.of(context);
        final system = mq.textScaler.scale(1);
        return Theme(
          data: buildMkaTheme(arabic: arabic),
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear((system * settings.textScale).clamp(0.8, 2.0)),
              disableAnimations: mq.disableAnimations || settings.reducedMotion,
            ),
            child: child!,
          ),
        );
      },
    );
  }
}
