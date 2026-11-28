import 'package:material_ui/material_ui.dart';

import '../illustrations/art.dart';
import '../tokens.dart';

/// Rounded pastel card with a large, accessible tap target and press feedback.
class MkaCard extends StatelessWidget {
  const MkaCard({
    super.key,
    required this.child,
    this.color = MkaColors.white,
    this.onTap,
    this.padding = const EdgeInsets.all(MkaSpace.l),
    this.radius = MkaRadii.lg,
    this.semanticLabel,
  });
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final card = DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: shape, boxShadow: mkaShadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MkaSizes.minTouch),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: card,
    );
  }
}

/// Illustrated category tile used on Home and hub screens.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.badge,
  });
  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return MkaCard(
      color: color,
      onTap: onTap,
      padding: const EdgeInsets.all(MkaSpace.m),
      semanticLabel: badge == null ? label : '$label, $badge',
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(builder: (context, box) {
              final d = (box.maxHeight * 0.5).clamp(40.0, 64.0);
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: d,
                    height: d,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: MkaColors.white, shape: BoxShape.circle),
                    child: FittedBox(child: Padding(padding: const EdgeInsets.all(6), child: icon)),
                  ),
                  const SizedBox(height: MkaSpace.s),
                  Flexible(
                    child: Text(label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleMedium),
                  ),
                ],
              );
            }),
          ),
          if (badge != null)
            PositionedDirectional(top: 0, end: 0, child: SmallBadge(text: badge!)),
        ],
      ),
    );
  }
}

class SmallBadge extends StatelessWidget {
  const SmallBadge({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: MkaColors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 11, color: MkaColors.forest)),
      );
}

/// Icon tile glyph: either a Material icon or a short Arabic text glyph.
class TileGlyph extends StatelessWidget {
  const TileGlyph.icon(this.icon, {super.key, this.color = MkaColors.emerald}) : text = null;
  const TileGlyph.text(this.text, {super.key, this.color = MkaColors.emerald}) : icon = null;
  final IconData? icon;
  final String? text;
  final Color color;
  @override
  Widget build(BuildContext context) => icon != null
      ? Icon(icon, size: 34, color: color)
      : Text(text!,
          textDirection: TextDirection.rtl,
          style: TextStyle(
              fontFamily: 'NotoNaskhArabic', fontSize: 24, fontWeight: FontWeight.w700, color: color, height: 1.2));
}

/// Gold star counter pill.
class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.count, this.label});
  final int count;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        excludeSemantics: label != null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: MkaColors.white, borderRadius: BorderRadius.circular(MkaRadii.md)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Star8(size: 22),
            const SizedBox(width: 6),
            Text('$count', style: Theme.of(context).textTheme.titleMedium),
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: MkaSpace.xl, bottom: MkaSpace.m),
        child: Semantics(
            header: true, child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
      );
}

/// Avatar = Noor in one of the palettes, inside a soft circle.
class AvatarBubble extends StatelessWidget {
  const AvatarBubble({super.key, required this.avatarId, this.size = 56, this.selected = false});
  final int avatarId;
  final double size;
  final bool selected;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: MkaMotion.fast,
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.1),
        decoration: BoxDecoration(
          color: MkaColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? MkaColors.gold : MkaColors.white, width: selected ? 4 : 2),
        ),
        child: NoorKitten(size: size * 0.8, avatarId: avatarId),
      );
}

/// Columns for a responsive grid of tiles.
int gridColumns(double width) => width >= 900
    ? 4
    : width >= MkaSizes.tabletBreakpoint
        ? 3
        : 2;

/// Wider tiles on tablets so the grid doesn't become a wall of tall cards.
double tileAspect(int columns) => columns >= 3 ? 1.35 : 1.05;
