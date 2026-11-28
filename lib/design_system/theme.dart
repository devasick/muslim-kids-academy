import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const _latin = 'Nunito';
const _arabic = 'NotoNaskhArabic';

ThemeData buildMkaTheme({required bool arabic}) {
  // Nunito has no Arabic glyphs, so Arabic text falls through to Noto Naskh Arabic while
  // Latin words inside Arabic UI (e.g. "English") keep the rounded Latin face.
  const family = _latin;
  const fallback = [_arabic];
  final scheme = ColorScheme.fromSeed(
    seedColor: MkaColors.emerald,
    primary: MkaColors.emerald,
    onPrimary: MkaColors.white,
    secondary: MkaColors.gold,
    onSecondary: MkaColors.text,
    surface: MkaColors.cream,
    onSurface: MkaColors.text,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: MkaColors.cream,
    fontFamily: family,
    fontFamilyFallback: fallback,
  );
  TextStyle s(double size, FontWeight w, {double? height}) => TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: w,
        color: MkaColors.text,
        height: height ?? (arabic ? 1.5 : 1.3),
      );
  return base.copyWith(
    // Start from the full base theme so every style (bodySmall, helper text…) gets our fonts.
    textTheme: base.textTheme
        .apply(fontFamily: family, fontFamilyFallback: fallback, bodyColor: MkaColors.text, displayColor: MkaColors.text)
        .merge(TextTheme(
      displaySmall: s(34, FontWeight.w900),
      headlineMedium: s(28, FontWeight.w800),
      headlineSmall: s(24, FontWeight.w800),
      titleLarge: s(21, FontWeight.w800),
      titleMedium: s(18, FontWeight.w700),
      bodyLarge: s(18, FontWeight.w600),
      bodyMedium: s(16, FontWeight.w600),
      labelLarge: s(18, FontWeight.w800),
      labelMedium: s(14, FontWeight.w700),
    )),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: MkaColors.emerald,
        foregroundColor: MkaColors.white,
        minimumSize: const Size(MkaSizes.minTouch * 2, MkaSizes.minTouch),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MkaRadii.md)),
        textStyle: s(18, FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: MkaColors.forest,
        minimumSize: const Size(MkaSizes.minTouch, MkaSizes.minTouch),
        textStyle: s(17, FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MkaColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(MkaRadii.md),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(MkaRadii.md),
        borderSide: const BorderSide(color: MkaColors.emerald, width: 2),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? MkaColors.white : null),
      trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? MkaColors.emerald : null),
    ),
  );
}
