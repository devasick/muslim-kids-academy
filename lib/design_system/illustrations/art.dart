import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Original vector art drawn in code, so no third-party illustration licence is needed.
/// Rule: never depict Allah or prophets. Only nature, objects, buildings and the mascot.

/// Colour palettes for Noor the kitten. Index = avatar id.
class NoorPalette {
  const NoorPalette(this.body, this.light, this.accent);
  final Color body;
  final Color light;
  final Color accent;

  static const all = [
    NoorPalette(Color(0xFFF2A65A), Color(0xFFFFF1DF), Color(0xFFD9813A)), // ginger
    NoorPalette(Color(0xFF9AA7B4), Color(0xFFF1F4F7), Color(0xFF6F7C89)), // grey
    NoorPalette(Color(0xFF7FB3E0), MkaColors.sky, Color(0xFF4A86BC)), // blue
    NoorPalette(Color(0xFFB59BE0), MkaColors.lavender, Color(0xFF8A6CC4)), // lavender
    NoorPalette(Color(0xFFF0B79A), MkaColors.peach, Color(0xFFD98B66)), // peach
    NoorPalette(Color(0xFF5DBB9C), MkaColors.mint, Color(0xFF2E8E6F)), // mint
  ];

  static NoorPalette of(int id) => all[id % all.length];
}

/// Noor, the friendly kitten mascot. [blink] 0..1 closes the eyes.
class NoorKitten extends StatelessWidget {
  const NoorKitten({super.key, this.size = 120, this.avatarId = 0, this.blink = 0, this.semanticLabel});
  final double size;
  final int avatarId;
  final double blink;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final art = CustomPaint(
      size: Size.square(size),
      painter: _NoorPainter(NoorPalette.of(avatarId), blink),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: art)
        : Semantics(label: semanticLabel, image: true, child: art);
  }
}

class _NoorPainter extends CustomPainter {
  _NoorPainter(this.p, this.blink);
  final NoorPalette p;
  final double blink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final fill = Paint()..isAntiAlias = true;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // tail curling up on the right
    line
      ..color = p.body
      ..strokeWidth = 8;
    canvas.drawPath(
        Path()
          ..moveTo(70, 88)
          ..cubicTo(92, 90, 96, 70, 86, 62),
        line);
    // body
    fill.color = p.body;
    canvas.drawOval(const Rect.fromLTWH(24, 60, 52, 38), fill);
    fill.color = p.light;
    canvas.drawOval(const Rect.fromLTWH(36, 68, 28, 26), fill);
    // paws
    fill.color = p.light;
    canvas.drawOval(const Rect.fromLTWH(30, 90, 16, 9), fill);
    canvas.drawOval(const Rect.fromLTWH(54, 90, 16, 9), fill);
    // ears
    fill.color = p.body;
    canvas.drawPath(
        Path()
          ..moveTo(20, 34)
          ..lineTo(22, 4)
          ..lineTo(44, 20)
          ..close(),
        fill);
    canvas.drawPath(
        Path()
          ..moveTo(80, 34)
          ..lineTo(78, 4)
          ..lineTo(56, 20)
          ..close(),
        fill);
    fill.color = const Color(0xFFFFB3BE);
    canvas.drawPath(
        Path()
          ..moveTo(25, 28)
          ..lineTo(26, 12)
          ..lineTo(37, 21)
          ..close(),
        fill);
    canvas.drawPath(
        Path()
          ..moveTo(75, 28)
          ..lineTo(74, 12)
          ..lineTo(63, 21)
          ..close(),
        fill);
    // head
    fill.color = p.body;
    canvas.drawOval(const Rect.fromLTWH(16, 14, 68, 56), fill);
    // muzzle
    fill.color = p.light;
    canvas.drawOval(const Rect.fromLTWH(34, 44, 32, 22), fill);
    // forehead stripes
    line
      ..color = p.accent
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(50, 17), const Offset(50, 25), line);
    canvas.drawLine(const Offset(43, 18), const Offset(44, 24), line);
    canvas.drawLine(const Offset(57, 18), const Offset(56, 24), line);
    // eyes
    final open = (1 - blink).clamp(0.0, 1.0);
    if (open > 0.15) {
      fill.color = MkaColors.white;
      canvas.drawOval(Rect.fromCenter(center: const Offset(37, 39), width: 17, height: 19 * open), fill);
      canvas.drawOval(Rect.fromCenter(center: const Offset(63, 39), width: 17, height: 19 * open), fill);
      fill.color = MkaColors.text;
      canvas.drawOval(Rect.fromCenter(center: const Offset(38, 40), width: 11, height: 14 * open), fill);
      canvas.drawOval(Rect.fromCenter(center: const Offset(62, 40), width: 11, height: 14 * open), fill);
      fill.color = MkaColors.white;
      canvas.drawCircle(const Offset(40.5, 36.5), 2.6 * open, fill);
      canvas.drawCircle(const Offset(64.5, 36.5), 2.6 * open, fill);
    } else {
      line
        ..color = MkaColors.text
        ..strokeWidth = 3;
      canvas.drawArc(Rect.fromCenter(center: const Offset(37, 38), width: 14, height: 9),
          0.2, math.pi - 0.4, false, line);
      canvas.drawArc(Rect.fromCenter(center: const Offset(63, 38), width: 14, height: 9),
          0.2, math.pi - 0.4, false, line);
    }
    // cheeks
    fill.color = const Color(0x55FF8A80);
    canvas.drawCircle(const Offset(27, 52), 5, fill);
    canvas.drawCircle(const Offset(73, 52), 5, fill);
    // nose
    fill.color = const Color(0xFFFF8FA3);
    canvas.drawPath(
        Path()
          ..moveTo(46, 49)
          ..lineTo(54, 49)
          ..lineTo(50, 54)
          ..close(),
        fill);
    // mouth "ω"
    line
      ..color = MkaColors.text
      ..strokeWidth = 1.8;
    canvas.drawArc(Rect.fromCenter(center: const Offset(46.5, 55), width: 7, height: 6),
        0.1, math.pi - 0.2, false, line);
    canvas.drawArc(Rect.fromCenter(center: const Offset(53.5, 55), width: 7, height: 6),
        0.1, math.pi - 0.2, false, line);
    // whiskers
    line
      ..color = MkaColors.text.withValues(alpha: 0.55)
      ..strokeWidth = 1.4;
    for (final (y, dy) in [(52.0, -3.0), (56.0, 0.0), (60.0, 3.0)]) {
      canvas.drawLine(Offset(34, y), Offset(14, y + dy), line);
      canvas.drawLine(Offset(66, y), Offset(86, y + dy), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NoorPainter old) => old.blink != blink || old.p != p;
}

/// A golden crescent moon.
class Crescent extends StatelessWidget {
  const Crescent({super.key, this.size = 48, this.color = MkaColors.gold});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _CrescentPainter(color));
}

class _CrescentPainter extends CustomPainter {
  _CrescentPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final outer = Path()..addOval(Rect.fromCircle(center: Offset(r, r), radius: r));
    final inner = Path()
      ..addOval(Rect.fromCircle(center: Offset(r * 1.45, r * 0.8), radius: r * 0.85));
    canvas.drawPath(Path.combine(PathOperation.difference, outer, inner),
        Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CrescentPainter old) => old.color != color;
}

/// Eight-pointed star (khatam), the core motif of the geometric pattern.
Path eightPointStar(Offset c, double r) {
  final path = Path();
  final inner = r * 0.62;
  for (var i = 0; i < 16; i++) {
    final a = -math.pi / 2 + i * math.pi / 8;
    final rr = i.isEven ? r : inner;
    final pt = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  return path..close();
}

class Star8 extends StatelessWidget {
  const Star8({super.key, this.size = 20, this.color = MkaColors.gold});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size), painter: _StarPainter(color));
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
      eightPointStar(size.center(Offset.zero), size.width / 2), Paint()..color = color);
  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

/// Subtle tiled Islamic geometric pattern for backgrounds.
class GeometricPattern extends StatelessWidget {
  const GeometricPattern({super.key, this.color = MkaColors.white, this.opacity = 0.12, this.tile = 56});
  final Color color;
  final double opacity;
  final double tile;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          painter: _PatternPainter(color.withValues(alpha: opacity), tile),
          size: Size.infinite,
        ),
      );
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.color, this.tile);
  final Color color;
  final double tile;
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var y = 0.0; y < size.height + tile; y += tile) {
      for (var x = 0.0; x < size.width + tile; x += tile) {
        canvas.drawPath(eightPointStar(Offset(x, y), tile * 0.36), stroke);
        canvas.drawCircle(Offset(x + tile / 2, y + tile / 2), tile * 0.08, stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.color != color || old.tile != tile;
}

/// Mosque silhouette: central dome, two minarets, arched door.
class MosqueArt extends StatelessWidget {
  const MosqueArt({super.key, this.width = 160, this.color = MkaColors.forest, this.accent = MkaColors.gold});
  final double width;
  final Color color;
  final Color accent;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(size: Size(width, width * 0.7), painter: _MosquePainter(color, accent)));
}

class _MosquePainter extends CustomPainter {
  _MosquePainter(this.color, this.accent);
  final Color color;
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 70);
    final p = Paint()..color = color;
    // base
    canvas.drawRRect(RRect.fromLTRBR(18, 38, 82, 70, const Radius.circular(3)), p);
    // dome
    canvas.drawPath(
        Path()
          ..moveTo(28, 40)
          ..cubicTo(28, 22, 42, 16, 50, 10)
          ..cubicTo(58, 16, 72, 22, 72, 40)
          ..close(),
        p);
    // minarets
    for (final x in [6.0, 86.0]) {
      canvas.drawRRect(RRect.fromLTRBR(x, 22, x + 8, 70, const Radius.circular(2)), p);
      canvas.drawPath(
          Path()
            ..moveTo(x - 1, 23)
            ..lineTo(x + 4, 10)
            ..lineTo(x + 9, 23)
            ..close(),
          p);
      canvas.drawRect(Rect.fromLTWH(x - 1.5, 34, 11, 2.5), p);
    }
    // finial crescent
    final a = Paint()..color = accent;
    canvas.drawCircle(const Offset(50, 6), 3, a);
    canvas.drawCircle(const Offset(51.4, 5.2), 2.4, p);
    // door and windows
    canvas.drawPath(
        Path()
          ..moveTo(43, 70)
          ..lineTo(43, 56)
          ..quadraticBezierTo(50, 46, 57, 56)
          ..lineTo(57, 70)
          ..close(),
        a);
    for (final x in [26.0, 68.0]) {
      canvas.drawPath(
          Path()
            ..moveTo(x, 58)
            ..lineTo(x, 50)
            ..quadraticBezierTo(x + 3, 45, x + 6, 50)
            ..lineTo(x + 6, 58)
            ..close(),
          a);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MosquePainter old) => old.color != color || old.accent != accent;
}

/// Ramadan lantern (fanous) with a warm glow.
class LanternArt extends StatelessWidget {
  const LanternArt({super.key, this.height = 90, this.color = MkaColors.gold, this.glow = MkaColors.white});
  final double height;
  final Color color;
  final Color glow;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(size: Size(height * 0.6, height), painter: _LanternPainter(color, glow)));
}

class _LanternPainter extends CustomPainter {
  _LanternPainter(this.color, this.glow);
  final Color color;
  final Color glow;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 60, size.height / 100);
    final p = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(30, 0), const Offset(30, 10), line);
    canvas.drawCircle(const Offset(30, 12), 4, line);
    canvas.drawPath(
        Path()
          ..moveTo(18, 26)
          ..lineTo(30, 14)
          ..lineTo(42, 26)
          ..close(),
        p);
    canvas.drawRRect(RRect.fromLTRBR(14, 26, 46, 30, const Radius.circular(2)), p);
    // glass body
    final body = Path()
      ..moveTo(16, 30)
      ..lineTo(44, 30)
      ..lineTo(48, 62)
      ..lineTo(38, 82)
      ..lineTo(22, 82)
      ..lineTo(12, 62)
      ..close();
    canvas.drawPath(body, Paint()..color = glow.withValues(alpha: 0.85));
    canvas.drawPath(body, line..strokeWidth = 2.5);
    canvas.drawLine(const Offset(30, 30), const Offset(30, 82), line..strokeWidth = 1.5);
    canvas.drawLine(const Offset(12, 62), const Offset(48, 62), line);
    // flame
    canvas.drawOval(const Rect.fromLTWH(26, 46, 8, 13), Paint()..color = const Color(0xFFFFA726));
    canvas.drawRRect(RRect.fromLTRBR(20, 82, 40, 88, const Radius.circular(2)), p);
    canvas.drawPath(
        Path()
          ..moveTo(24, 88)
          ..lineTo(30, 98)
          ..lineTo(36, 88)
          ..close(),
        p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LanternPainter old) => old.color != color || old.glow != glow;
}

/// Open book, used for Learn onboarding.
class BookArt extends StatelessWidget {
  const BookArt({super.key, this.width = 160});
  final double width;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(size: Size(width, width * 0.62), painter: _BookPainter()));
}

class _BookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 62);
    final cover = Paint()..color = MkaColors.emerald;
    canvas.drawPath(
        Path()
          ..moveTo(50, 14)
          ..quadraticBezierTo(26, 2, 2, 10)
          ..lineTo(2, 56)
          ..quadraticBezierTo(26, 48, 50, 60)
          ..quadraticBezierTo(74, 48, 98, 56)
          ..lineTo(98, 10)
          ..quadraticBezierTo(74, 2, 50, 14)
          ..close(),
        cover);
    final page = Paint()..color = MkaColors.white;
    canvas.drawPath(
        Path()
          ..moveTo(50, 16)
          ..quadraticBezierTo(28, 6, 7, 12)
          ..lineTo(7, 51)
          ..quadraticBezierTo(28, 45, 50, 55)
          ..close(),
        page);
    canvas.drawPath(
        Path()
          ..moveTo(50, 16)
          ..quadraticBezierTo(72, 6, 93, 12)
          ..lineTo(93, 51)
          ..quadraticBezierTo(72, 45, 50, 55)
          ..close(),
        page);
    final ln = Paint()
      ..color = MkaColors.mint
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = 22.0 + i * 7;
      canvas.drawLine(Offset(14, y), Offset(42, y + 2), ln);
      canvas.drawLine(Offset(58, y + 2), Offset(86, y), ln);
    }
    canvas.drawPath(eightPointStar(const Offset(50, 6), 5), Paint()..color = MkaColors.gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BookPainter old) => false;
}
