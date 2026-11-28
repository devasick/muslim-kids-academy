import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in main() (and in tests) with a real instance.
final sharedPrefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError());

class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.localeCode,
    this.narration = true,
    this.soundEffects = true,
    this.reducedMotion = false,
    this.textScale = 1.0,
    this.activeProfileId,
  });

  final bool onboardingDone;

  /// null = follow device language.
  final String? localeCode;
  final bool narration;
  final bool soundEffects;
  final bool reducedMotion;
  final double textScale;
  final int? activeProfileId;

  AppSettings copyWith({
    bool? onboardingDone,
    String? Function()? localeCode,
    bool? narration,
    bool? soundEffects,
    bool? reducedMotion,
    double? textScale,
    int? Function()? activeProfileId,
  }) =>
      AppSettings(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        localeCode: localeCode != null ? localeCode() : this.localeCode,
        narration: narration ?? this.narration,
        soundEffects: soundEffects ?? this.soundEffects,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        textScale: textScale ?? this.textScale,
        activeProfileId: activeProfileId != null ? activeProfileId() : this.activeProfileId,
      );
}

abstract final class _K {
  static const onboardingDone = 'onboardingDone';
  static const locale = 'localeCode';
  static const narration = 'narration';
  static const sfx = 'soundEffects';
  static const motion = 'reducedMotion';
  static const textScale = 'textScale';
  static const profile = 'activeProfileId';
}

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences get _p => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    return AppSettings(
      onboardingDone: p.getBool(_K.onboardingDone) ?? false,
      localeCode: p.getString(_K.locale),
      narration: p.getBool(_K.narration) ?? true,
      soundEffects: p.getBool(_K.sfx) ?? true,
      reducedMotion: p.getBool(_K.motion) ?? false,
      textScale: p.getDouble(_K.textScale) ?? 1.0,
      activeProfileId: p.getInt(_K.profile),
    );
  }

  Future<void> setLocale(String? code) async {
    code == null ? await _p.remove(_K.locale) : await _p.setString(_K.locale, code);
    state = state.copyWith(localeCode: () => code);
  }

  Future<void> setNarration(bool v) async {
    await _p.setBool(_K.narration, v);
    state = state.copyWith(narration: v);
  }

  Future<void> setSoundEffects(bool v) async {
    await _p.setBool(_K.sfx, v);
    state = state.copyWith(soundEffects: v);
  }

  Future<void> setReducedMotion(bool v) async {
    await _p.setBool(_K.motion, v);
    state = state.copyWith(reducedMotion: v);
  }

  Future<void> setTextScale(double v) async {
    final clamped = v.clamp(0.9, 1.5).toDouble();
    await _p.setDouble(_K.textScale, clamped);
    state = state.copyWith(textScale: clamped);
  }

  Future<void> completeOnboarding({required int profileId}) async {
    await _p.setInt(_K.profile, profileId);
    await _p.setBool(_K.onboardingDone, true);
    state = state.copyWith(onboardingDone: true, activeProfileId: () => profileId);
  }

  Future<void> clearAll() async {
    await _p.clear();
    state = const AppSettings();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
