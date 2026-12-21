import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// The Claude band's own colours (DESIGN-V2 `MtClaudeBand`): Gris 5 in light,
/// Rojo 5 with a Rojo 1 edge in dark; inside it text Gris 1, dim Gris, accent
/// Rojo 1, hairlines Gris 4 (dark: Rojo 4). Every component inside picks
/// them up through the theme, so a seat row looks right on the band.
class MtBandTheme extends StatelessWidget {
  const MtBandTheme({required this.child, super.key});

  final Widget child;

  static MtColors colors(Brightness b) {
    final dark = b == Brightness.dark;
    return MtColors.of(b).copyWith(
      ink: dark ? MtPalette.rojo5 : MtPalette.gris5,
      inkRaised: dark ? MtPalette.rojo5 : MtPalette.gris5,
      inkSunken: MtPalette.gris4,
      line: dark ? MtPalette.rojo4 : MtPalette.gris4,
      text: MtPalette.gris1,
      textDim: MtPalette.gris,
      accent: MtPalette.rojo1,
      onAccent: MtPalette.rojo5,
      // The page's hover red would sit under the dark label (R4-desktop 1).
      accentHover: MtPalette.rojo1Tint,
      warnText: MtPalette.rojo1,
      stateOff: MtPalette.gris3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! MtColors),
          colors(theme.brightness),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: MtPalette.gris1),
        child: child,
      ),
    );
  }
}

/// The band surface: radius 14, padding 16, three flat hexagons top right
/// (decorative, behind the content).
class MtBandSurface extends StatelessWidget {
  const MtBandSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return MtBandTheme(
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: dark ? MtPalette.rojo5 : MtPalette.gris5,
          borderRadius: context.mtShape.radiusXl,
          border: Border.all(color: dark ? MtPalette.rojo1 : MtPalette.gris4),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -38,
              width: 150,
              height: 130,
              child: ExcludeSemantics(
                child: Stack(
                  children: [
                    Positioned(
                      right: 22,
                      top: 12,
                      width: 96,
                      height: 84,
                      child: _Hex(dark ? MtPalette.rojo4 : MtPalette.rojo),
                    ),
                    const Positioned(
                      right: 6,
                      top: 92,
                      width: 44,
                      height: 38,
                      child: _Hex(MtPalette.gris4),
                    ),
                    Positioned(
                      right: 118,
                      top: 40,
                      width: 28,
                      height: 24,
                      child: _Hex(MtPalette.rojo1.withValues(alpha: 0.55)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}

class _Hex extends StatelessWidget {
  const _Hex(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(shape: const MtHexagon(), color: color),
  );
}

/// Kicker "CLAUDE PARA SOCIOS" in Rojo 1.
class MtBandKicker extends StatelessWidget {
  const MtBandKicker({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.clKicker.toUpperCase(),
    style: TextStyle(
      fontSize: MtFontSize.sm,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8,
      color: context.mtColors.accent,
    ),
  );
}

/// Band title 20 / 700, max width 250, with the count hexagon from 2.
class MtBandTitle extends StatelessWidget {
  const MtBandTitle(this.text, {this.count = 0, super.key});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 290),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: text),
              if (count >= 2)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: MtSeatCountBadge(count: count),
                  ),
                ),
            ],
          ),
          style: TextStyle(
            fontSize: MtFontSize.md,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: context.mtColors.text,
          ),
        ),
      ),
    );
  }
}

/// Hexagon 30x26 in Rojo 1 with the count in Rojo 5; only from 2 accounts.
class MtSeatCountBadge extends StatelessWidget {
  const MtSeatCountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 26,
    alignment: Alignment.center,
    decoration: const ShapeDecoration(
      shape: MtHexagon(),
      color: MtPalette.rojo1,
    ),
    child: Text(
      '$count',
      style: const TextStyle(
        fontSize: MtFontSize.sm,
        fontWeight: FontWeight.w700,
        color: MtPalette.rojo5,
      ),
    ),
  );
}

/// One dim sentence on the band (13, line height 1.45, `textDim`).
class ClaudeDimNote extends StatelessWidget {
  const ClaudeDimNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: MtFontSize.sm,
      height: 1.45,
      color: context.mtColors.textDim,
    ),
  );
}
