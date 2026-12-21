import 'package:material_ui/material_ui.dart';

/// 4 px grid (03-design-language 5). Nothing in between these steps.
@immutable
class MtSpacing extends ThemeExtension<MtSpacing> {
  const MtSpacing({
    required this.s1,
    required this.s2,
    required this.s3,
    required this.s4,
    required this.s5,
    required this.s6,
    required this.s7,
    required this.s8,
    required this.tap,
    required this.tapLg,
  });

  final double s1;
  final double s2;
  final double s3;
  final double s4;
  final double s5;
  final double s6;
  final double s7;
  final double s8;

  /// Minimum tap target.
  final double tap;
  final double tapLg;

  static const MtSpacing base = MtSpacing(
    s1: 4,
    s2: 8,
    s3: 12,
    s4: 16,
    s5: 24,
    s6: 32,
    s7: 48,
    s8: 64,
    tap: 44,
    tapLg: 52,
  );

  @override
  MtSpacing copyWith({
    double? s1,
    double? s2,
    double? s3,
    double? s4,
    double? s5,
    double? s6,
    double? s7,
    double? s8,
    double? tap,
    double? tapLg,
  }) {
    return MtSpacing(
      s1: s1 ?? this.s1,
      s2: s2 ?? this.s2,
      s3: s3 ?? this.s3,
      s4: s4 ?? this.s4,
      s5: s5 ?? this.s5,
      s6: s6 ?? this.s6,
      s7: s7 ?? this.s7,
      s8: s8 ?? this.s8,
      tap: tap ?? this.tap,
      tapLg: tapLg ?? this.tapLg,
    );
  }

  @override
  MtSpacing lerp(ThemeExtension<MtSpacing>? other, double t) {
    if (other is! MtSpacing) return this;
    double mix(double a, double b) => a + (b - a) * t;
    return MtSpacing(
      s1: mix(s1, other.s1),
      s2: mix(s2, other.s2),
      s3: mix(s3, other.s3),
      s4: mix(s4, other.s4),
      s5: mix(s5, other.s5),
      s6: mix(s6, other.s6),
      s7: mix(s7, other.s7),
      s8: mix(s8, other.s8),
      tap: mix(tap, other.tap),
      tapLg: mix(tapLg, other.tapLg),
    );
  }
}
