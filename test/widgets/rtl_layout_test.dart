import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/features/home/home_screen.dart';
import 'package:muslim_kids_academy/features/onboarding/onboarding_screen.dart';

import '../helpers.dart';

const sizes = {
  'small phone': Size(320, 640),
  'phone': Size(400, 860),
  'tablet portrait': Size(820, 1180),
  'tablet landscape': Size(1366, 1024),
};

void main() {
  testWidgets('Arabic locale renders RTL with Arabic strings', (tester) async {
    await pumpApp(tester, onboarded: true, locale: 'ar', nickname: 'مريم');
    await settle(tester);
    final ctx = tester.element(find.byType(HomeScreen));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(find.text('السلام عليكم يا مريم!'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
  });

  testWidgets('device language is followed when no override', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ar')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);
    await settle(tester);
    expect(find.text('مرحبًا بك في أكاديمية الأطفال المسلمين'), findsOneWidget);
  });

  testWidgets('unsupported device language falls back to English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);
    await settle(tester);
    expect(find.text('Welcome to Muslim Kids Academy'), findsOneWidget);
  });

  // Any RenderFlex overflow fails the test automatically.
  for (final locale in ['en', 'ar']) {
    for (final e in sizes.entries) {
      testWidgets('no overflow: home + tabs, $locale, ${e.key}', (tester) async {
        await pumpApp(tester, onboarded: true, locale: locale, size: e.value);
        await settle(tester);
        expect(find.byType(HomeScreen), findsOneWidget);
        await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -2000));
        await tester.pumpAndSettle();
        for (final i in [1, 2, 3, 4]) {
          final nav = find.descendant(of: find.byType(Row).last, matching: find.byType(InkWell));
          await tester.tap(nav.at(i));
          await tester.pumpAndSettle();
        }
      });

      testWidgets('no overflow: onboarding + setup, $locale, ${e.key}', (tester) async {
        await pumpApp(tester, locale: locale, size: e.value);
        await settle(tester);
        expect(find.byType(OnboardingScreen), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
        }
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
      });
    }
  }

  testWidgets('large text (1.5×) does not overflow home on a phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await pumpApp(tester, onboarded: true);
    app.prefs.setDouble('textScale', 1.2);
    await settle(tester);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
  });
}
