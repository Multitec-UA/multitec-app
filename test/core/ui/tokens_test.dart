import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/design/theme/theme.dart';

void main() {
  group('theme from tokens', () {
    for (final b in Brightness.values) {
      test('${b.name} theme carries every token extension', () {
        final t = buildMtTheme(b);
        expect(t.extension<MtColors>(), MtColors.of(b));
        expect(t.extension<MtSpacing>(), isNotNull);
        expect(t.extension<MtShape>(), isNotNull);
        expect(t.colorScheme.primary, MtColors.of(b).accent);
        expect(t.scaffoldBackgroundColor, MtColors.of(b).ink);
        expect(t.textTheme.bodyLarge?.fontFamily, 'Ubuntu');
        expect(t.textTheme.bodyLarge?.fontSize, 16);
      });
    }

    test('brand red is the light accent', () {
      expect(MtColors.light.accent, const Color(0xFFA30006));
      expect(MtColors.dark.accent, const Color(0xFFFF3A41));
    });

    test('type scale is 13 / 16 / 20 / 26 / 34 / 44', () {
      final t = themeLight.textTheme;
      expect(
        {
          t.bodySmall?.fontSize,
          t.bodyLarge?.fontSize,
          t.titleLarge?.fontSize,
          t.headlineMedium?.fontSize,
          t.headlineLarge?.fontSize,
          t.displayMedium?.fontSize,
        },
        {13.0, 16.0, 20.0, 26.0, 34.0, 44.0},
      );
    });

    test('colors really interpolate (theme switch can animate)', () {
      final mid = MtColors.light.lerp(MtColors.dark, 0.5);
      expect(mid.ink, Color.lerp(MtColors.light.ink, MtColors.dark.ink, 0.5));
      final start = MtColors.light.lerp(MtColors.dark, 0);
      expect(start.accent, MtColors.light.accent);
      expect(start.text, MtColors.light.text);
    });

    test('legacy AppColors API still answers, derived from the tokens', () {
      expect(lightColors.primaryBase, MtColors.light.accent);
      expect(darkColors.background, MtColors.dark.ink);
      expect(lightColors.textPrimary, MtColors.light.text);
    });

    test('spacing is on the 4 px grid and the tap target is 44', () {
      const s = MtSpacing.base;
      for (final v in [s.s1, s.s2, s.s3, s.s4, s.s5, s.s6, s.s7, s.s8]) {
        expect(v % 4, 0);
      }
      expect(s.tap, 44);
    });

    test('motion is 160 ms', () {
      expect(MtMotion.dur, const Duration(milliseconds: 160));
    });
  });

  group('MtHexagon', () {
    const rect = Rect.fromLTWH(10, 20, 100, 100);

    test('flat-top touches the left and right edges at mid height', () {
      final path = const MtHexagon().getOuterPath(rect);
      expect(path.contains(const Offset(11, 70)), isTrue);
      expect(path.contains(const Offset(109, 70)), isTrue);
      // Corners of the bounding box are outside.
      expect(path.contains(const Offset(11, 21)), isFalse);
      expect(path.contains(const Offset(109, 119)), isFalse);
    });

    test('pointy-top touches the top and bottom, not the side corners', () {
      final path = const MtHexagon(pointy: true).getOuterPath(rect);
      expect(path.contains(const Offset(60, 21)), isTrue);
      expect(path.contains(const Offset(60, 119)), isTrue);
      expect(path.contains(const Offset(11, 21)), isFalse);
    });

    test('bounds stay inside the rectangle', () {
      final b = mtHexagonPath(rect).getBounds();
      expect(b.left, greaterThanOrEqualTo(rect.left));
      expect(b.top, greaterThanOrEqualTo(rect.top));
      expect(b.right, lessThanOrEqualTo(rect.right));
      expect(b.bottom, lessThanOrEqualTo(rect.bottom));
    });

    test('equality and clipper reclip', () {
      expect(const MtHexagon(), const MtHexagon());
      expect(const MtHexagon(pointy: true), isNot(const MtHexagon()));
      expect(
        const MtHexagonClipper().shouldReclip(
          const MtHexagonClipper(pointy: true),
        ),
        isTrue,
      );
    });
  });
}
