@Tags(['screenshots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/design_system/illustrations/art.dart' show Crescent, GeometricPattern, Star8;
import 'package:muslim_kids_academy/design_system/tokens.dart';

import 'screenshots_test.dart' show loadFonts;

/// Renders icon/feature-graphic backgrounds; tool/brand_compose.py adds the boy illustration:
///   flutter test test/screenshots/brand_assets_test.dart --tags screenshots --run-skipped --update-goldens
void main() {
  setUpAll(loadFonts);

  Future<void> render(WidgetTester tester, Size size, Widget child, String name) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(key: const Key('art'), child: child),
    ));
    await expectLater(find.byKey(const Key('art')), matchesGoldenFile('../../docs/brand/$name.png'));
  }

  testWidgets('app icon 1024', (tester) async {
    await render(
      tester,
      const Size(1024, 1024),
      Container(
        color: MkaColors.emerald,
        child: Stack(children: const [
          Positioned.fill(child: GeometricPattern(opacity: 0.09, tile: 150)),
          Positioned(top: 120, right: 120, child: Crescent(size: 150)),
          Positioned(top: 200, left: 140, child: Star8(size: 56)),
          Positioned(top: 110, left: 300, child: Star8(size: 34)),
        ]),
      ),
      'icon_bg_1024',
    );
  });

  testWidgets('feature graphic 1024x500', (tester) async {
    await render(
      tester,
      const Size(1024, 500),
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [MkaColors.emerald, MkaColors.forest]),
        ),
        child: Stack(children: [
          const Positioned.fill(child: GeometricPattern(opacity: 0.08, tile: 90)),
          const Positioned(right: 300, top: 50, child: Crescent(size: 80)),
          const Positioned(right: 60, top: 70, child: Star8(size: 30)),
          Positioned(
            left: 64,
            top: 150,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Muslim Kids Academy',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 50, fontWeight: FontWeight.w900, color: MkaColors.white)),
              SizedBox(height: 12),
              Text('Learn, Play & Grow with Islam',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 30, fontWeight: FontWeight.w800, color: MkaColors.gold)),
              SizedBox(height: 18),
              Text('Free • No ads • Offline',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 26, fontWeight: FontWeight.w700, color: MkaColors.white)),
            ]),
          ),
        ]),
      ),
      'feature_bg',
    );
  });
}
