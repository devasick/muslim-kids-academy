import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> make(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('defaults: follow device language, audio on, motion on', () async {
    final s = (await make({})).read(settingsProvider);
    expect(s.onboardingDone, isFalse);
    expect(s.localeCode, isNull);
    expect(s.narration, isTrue);
    expect(s.reducedMotion, isFalse);
    expect(s.textScale, 1.0);
  });

  test('changes persist across a restart', () async {
    final c = await make({});
    final n = c.read(settingsProvider.notifier);
    await n.setLocale('ar');
    await n.setReducedMotion(true);
    await n.setTextScale(9); // clamped
    await n.completeOnboarding(profileId: 7);

    final prefs = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
    addTearDown(c2.dispose);
    final s = c2.read(settingsProvider);
    expect(s.localeCode, 'ar');
    expect(s.reducedMotion, isTrue);
    expect(s.textScale, 1.5);
    expect(s.onboardingDone, isTrue);
    expect(s.activeProfileId, 7);

    await c2.read(settingsProvider.notifier).setLocale(null);
    expect(c2.read(settingsProvider).localeCode, isNull);
  });

  test('clearAll resets to defaults', () async {
    final c = await make({'onboardingDone': true, 'localeCode': 'ar'});
    await c.read(settingsProvider.notifier).clearAll();
    expect(c.read(settingsProvider).onboardingDone, isFalse);
    expect(c.read(settingsProvider).localeCode, isNull);
  });
}
