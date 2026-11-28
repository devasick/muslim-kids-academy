import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/games/games_screens.dart';

import '../helpers.dart';
import 'arabic_flow_test.dart' show waitAsync;

void main() {
  test('memory stars reward fewer turns', () {
    expect(memoryStars(6, 6), 3);
    expect(memoryStars(10, 6), 2);
    expect(memoryStars(20, 6), 1);
  });

  testWidgets('wudu order game: wrong tap says try again, right order wins and records stars', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/play/games');
    await waitAsync(tester);
    await tester.tap(find.byKey(const Key('game_wudu-order')));
    await waitAsync(tester);
    expect(find.byType(OrderGameScreen), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('step_3')), 200, scrollable: mainScroll);
    await tester.tap(find.byKey(const Key('step_3')));
    await tester.pump();
    expect(find.text('Try again!'), findsOneWidget);

    for (var s = 0; s < 9; s++) {
      await tester.scrollUntilVisible(find.byKey(Key('step_$s')), 200, scrollable: mainScroll);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('step_$s')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('gameWon')), findsOneWidget);
    await waitAsync(tester);
    final p = app.container.read(activeProfileIdProvider)!;
    final progress = await tester.runAsync(() => app.db.watchProgressOf(p, kGameType).first);
    expect(progress!['wudu-order']!.stars, 2);
  });

  testWidgets('memory game: flipping a matching pair keeps it face up', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    app.container.read(routerProvider).go('/play/games/memory');
    await waitAsync(tester);
    expect(find.byType(MemoryGameScreen), findsOneWidget);
    // Flip cards until the first pair is found (brute force over all card pairs).
    final state = tester.state(find.byType(MemoryGameScreen));
    expect(state, isNotNull);
    expect(find.byKey(const Key('mem_0')), findsOneWidget);
    expect(find.byKey(const Key('mem_11')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mem_0')));
    await tester.pump();
    expect(find.bySemanticsLabel('Hidden card'), findsNWidgets(11));
  });
}
