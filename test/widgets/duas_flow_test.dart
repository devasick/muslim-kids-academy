import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';
import 'package:muslim_kids_academy/core/database/providers.dart';
import 'package:muslim_kids_academy/core/router/app_router.dart';
import 'package:muslim_kids_academy/features/duas/duas_screens.dart';

import '../helpers.dart';
import 'arabic_flow_test.dart' show waitAsync;

void main() {
  testWidgets('home → Duas → dua detail, favourite and practise to learn it', (tester) async {
    final app = await pumpApp(tester, onboarded: true);
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('cat_duas')), 200, scrollable: mainScroll);
    await tester.ensureVisible(find.byKey(const Key('cat_duas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cat_duas')));
    await waitAsync(tester);
    expect(find.byType(DuasScreen), findsOneWidget);
    expect(find.text('Eating & drinking'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dua_before_eating')));
    await waitAsync(tester);
    expect(find.byType(DuaDetailScreen), findsOneWidget);
    expect(find.text('Before eating'), findsOneWidget);
    expect(find.text('Bismi l-lāh'), findsOneWidget);
    expect(find.byKey(const Key('listenButton')), findsOneWidget);
    expect(find.textContaining('https://islamhouse.com/en/books/39062/'), findsOneWidget);
    expect(find.text('DRAFT – not yet reviewed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('favButton')));
    await waitAsync(tester);
    final profile = app.container.read(activeProfileIdProvider)!;
    final favs = await tester.runAsync(() => app.db.watchFavoriteIds(profile, kDuaType).first);
    expect(favs, {'before_eating'});

    await tester.scrollUntilVisible(find.byKey(const Key('hideButton')), 200, scrollable: mainScroll);
    await tester.ensureVisible(find.byKey(const Key('hideButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hideButton')));
    await tester.pumpAndSettle();
    expect(find.text('Bismi l-lāh'), findsNothing);
    for (var i = 0; i < kPracticeTarget; i++) {
      await tester.tap(find.byKey(const Key('saidItButton')));
      await tester.pump();
    }
    await waitAsync(tester);
    expect(find.text('Well done! You learned this dua.'), findsOneWidget);
    final progress = await tester.runAsync(() => app.db.watchProgressOf(profile, kDuaType).first);
    expect(progress!['before_eating']!.status, ProgressStatus.completed);
    expect(progress['before_eating']!.stars, 3);

    // Favourites section appears on the list.
    app.container.read(routerProvider).go('/learn/duas');
    await waitAsync(tester);
    expect(find.text('My favourites'), findsOneWidget);
  });

  testWidgets('dua detail renders in Arabic without overflow', (tester) async {
    final app = await pumpApp(tester, onboarded: true, locale: 'ar', size: const Size(360, 740));
    await settle(tester);
    app.container.read(routerProvider).go('/learn/duas/riding');
    await waitAsync(tester);
    expect(find.text('عند الركوب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
