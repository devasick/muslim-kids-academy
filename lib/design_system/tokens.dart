import 'package:material_ui/material_ui.dart';

/// Brand colour tokens. Gold is decorative only: never use it for text on light backgrounds.
abstract final class MkaColors {
  static const emerald = Color(0xFF16866D);
  static const forest = Color(0xFF124D40);
  static const gold = Color(0xFFF5C451);
  static const sky = Color(0xFFDCEEFF);
  static const lavender = Color(0xFFE8DFF8);
  static const peach = Color(0xFFFFE1CC);
  static const mint = Color(0xFFDDF4E5);
  static const cream = Color(0xFFFFF9EF);
  static const text = Color(0xFF20352F);
  static const white = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFF4E625C);
}

abstract final class MkaRadii {
  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 24.0;
  static const xl = 28.0;
}

abstract final class MkaSpace {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;
}

abstract final class MkaSizes {
  /// Minimum touch target for children (above the 48dp platform guideline).
  static const minTouch = 56.0;
  static const tabletBreakpoint = 600.0;
}

abstract final class MkaMotion {
  static const fast = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 600);
  static const curve = Curves.easeOutCubic;
}

/// Soft card shadow used throughout.
const mkaShadow = [
  BoxShadow(color: Color(0x1A124D40), blurRadius: 16, offset: Offset(0, 6)),
];
