import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    final still = MediaQuery.disableAnimationsOf(context);
    still ? _c.value = 1 : _c.forward();
    _timer = Timer(Duration(milliseconds: still ? 400 : 1700), _next);
  }

  void _next() {
    if (!mounted) return;
    final done = ref.read(settingsProvider).onboardingDone;
    context.go(done ? Routes.home : Routes.onboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final fade = CurvedAnimation(parent: _c, curve: const Interval(0, 0.6, curve: Curves.easeOut));
    final pop = CurvedAnimation(parent: _c, curve: const Interval(0, 0.7, curve: Curves.elasticOut));
    final text = CurvedAnimation(parent: _c, curve: const Interval(0.4, 1, curve: Curves.easeOut));
    return Scaffold(
      backgroundColor: MkaColors.emerald,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const GeometricPattern(opacity: 0.08),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: fade,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.6, end: 1.0).animate(pop),
                      child: SizedBox(
                        width: 200,
                        height: 190,
                        child: Stack(children: [
                          const PositionedDirectional(top: 0, end: 10, child: Crescent(size: 54)),
                          const PositionedDirectional(top: 46, start: 8, child: Star8(size: 18)),
                          const PositionedDirectional(top: 14, start: 50, child: Star8(size: 12)),
                          const PositionedDirectional(top: 70, end: 4, child: Star8(size: 14)),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: NoorKitten(size: 140, semanticLabel: 'Noor'),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: MkaSpace.xl),
                  FadeTransition(
                    opacity: text,
                    child: Column(children: [
                      Text(l.appTitle,
                          textAlign: TextAlign.center,
                          style: t.headlineMedium?.copyWith(color: MkaColors.white)),
                      const SizedBox(height: MkaSpace.s),
                      Text(l.tagline,
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(color: MkaColors.gold)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
