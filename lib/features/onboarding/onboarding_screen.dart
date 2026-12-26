import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog/modules.dart';
import '../../core/router/app_router.dart';
import '../../design_system/illustrations/art.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _next(bool last) {
    if (last) {
      context.go(Routes.setup);
      return;
    }
    final still = MediaQuery.disableAnimationsOf(context);
    still
        ? _pc.jumpToPage(_page + 1)
        : _pc.nextPage(duration: MkaMotion.medium, curve: MkaMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      (MkaColors.mint, l.onboardWelcomeTitle, l.onboardWelcomeBody, const _WelcomeArt()),
      (MkaColors.sky, l.onboardLearnTitle, l.onboardLearnBody, const BookArt(width: 200)),
      if (moduleById('games')!.available)
        (MkaColors.peach, l.onboardPlayTitle, l.onboardPlayBody, const _PlayArt()),
      (MkaColors.lavender, l.onboardGrowTitle, l.onboardGrowBody, const _GrowArt()),
    ];
    final last = _page == pages.length - 1;
    final bg = pages[_page].$1;
    return AnimatedContainer(
      duration: MkaMotion.medium,
      color: bg,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.all(MkaSpace.s),
                  child: TextButton(onPressed: () => context.go(Routes.setup), child: Text(l.skip)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => _OnboardPage(
                    title: pages[i].$2,
                    body: pages[i].$3,
                    art: pages[i].$4,
                  ),
                ),
              ),
              Semantics(
                label: '${_page + 1} / ${pages.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: MkaMotion.fast,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 28 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == _page ? MkaColors.emerald : MkaColors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(MkaSpace.xl),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _next(last),
                    child: Text(last ? l.letsBegin : l.next),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({required this.title, required this.body, required this.art});
  final String title;
  final String body;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: MkaSpace.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 240,
                    height: 240,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MkaColors.white.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: art,
                  ),
                  const SizedBox(height: MkaSpace.xxl),
                  Semantics(
                      header: true,
                      child: Text(title, textAlign: TextAlign.center, style: t.headlineMedium)),
                  const SizedBox(height: MkaSpace.m),
                  Text(body, textAlign: TextAlign.center, style: t.bodyLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeArt extends StatelessWidget {
  const _WelcomeArt();
  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 190,
        height: 170,
        child: Stack(children: [
          PositionedDirectional(top: 0, end: 6, child: Crescent(size: 46)),
          PositionedDirectional(top: 30, start: 10, child: Star8(size: 16)),
          Align(alignment: Alignment.bottomCenter, child: NoorKitten(size: 130)),
        ]),
      );
}

class _PlayArt extends StatelessWidget {
  const _PlayArt();
  @override
  Widget build(BuildContext context) => const Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          LanternArt(height: 110),
          SizedBox(width: 8),
          NoorKitten(size: 100, avatarId: 1),
        ],
      );
}

class _GrowArt extends StatelessWidget {
  const _GrowArt();
  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 200,
        height: 170,
        child: Stack(children: [
          Align(alignment: Alignment.bottomCenter, child: MosqueArt(width: 180)),
          PositionedDirectional(top: 0, start: 20, child: Star8(size: 26)),
          PositionedDirectional(top: 10, end: 24, child: Star8(size: 20)),
          PositionedDirectional(top: 40, start: 90, child: Star8(size: 14)),
        ]),
      );
}
