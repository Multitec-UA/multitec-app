import 'package:material_ui/material_ui.dart';

/// Radii (03-design-language 4). Blocky shapes, no pills; the hexagon is the
/// only decorative shape (see `MtHexagon`).
@immutable
class MtShape extends ThemeExtension<MtShape> {
  const MtShape({
    required this.rSm,
    required this.r,
    required this.rLg,
    required this.rXl,
  });

  final double rSm;
  final double r;
  final double rLg;
  final double rXl;

  static const MtShape base = MtShape(rSm: 3, r: 5, rLg: 8, rXl: 14);

  BorderRadius get radiusSm => BorderRadius.circular(rSm);
  BorderRadius get radius => BorderRadius.circular(r);
  BorderRadius get radiusLg => BorderRadius.circular(rLg);
  BorderRadius get radiusXl => BorderRadius.circular(rXl);

  @override
  MtShape copyWith({double? rSm, double? r, double? rLg, double? rXl}) {
    return MtShape(
      rSm: rSm ?? this.rSm,
      r: r ?? this.r,
      rLg: rLg ?? this.rLg,
      rXl: rXl ?? this.rXl,
    );
  }

  @override
  MtShape lerp(ThemeExtension<MtShape>? other, double t) {
    if (other is! MtShape) return this;
    double mix(double a, double b) => a + (b - a) * t;
    return MtShape(
      rSm: mix(rSm, other.rSm),
      r: mix(r, other.r),
      rLg: mix(rLg, other.rLg),
      rXl: mix(rXl, other.rXl),
    );
  }
}
