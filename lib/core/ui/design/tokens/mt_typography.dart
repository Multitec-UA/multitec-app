import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/mt_colors.dart';

/// Type scale 13 / 16 / 20 / 26 / 34 / 44 (03-design-language 3), Ubuntu.
abstract final class MtFontSize {
  static const double sm = 13;
  static const double base = 16;
  static const double md = 20;
  static const double lg = 26;
  static const double xl = 34;
  static const double xxl = 44;
  static const double hero = 56;
}

abstract final class MtTypography {
  static const String family = 'Ubuntu';

  /// Amounts of money ("45,00 €"), as in the design system. Bundled as a
  /// Latin subset of the bold weight only.
  static const String mono = 'MartianMono';

  /// Mono-style figures for amounts and member numbers.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle _s(
    Color color,
    double size,
    FontWeight weight, {
    double height = 1.55,
    double spacing = 0,
  }) => TextStyle(
    fontFamily: family,
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: spacing,
  );

  static TextTheme textTheme(MtColors c) {
    return TextTheme(
      displayLarge: _s(c.text, MtFontSize.hero, FontWeight.w700, height: 1.15),
      displayMedium: _s(c.text, MtFontSize.xxl, FontWeight.w700, height: 1.15),
      displaySmall: _s(c.text, MtFontSize.xl, FontWeight.w700, height: 1.15),
      headlineLarge: _s(c.text, MtFontSize.xl, FontWeight.w700, height: 1.15),
      headlineMedium: _s(c.text, MtFontSize.lg, FontWeight.w700, height: 1.2),
      headlineSmall: _s(c.text, MtFontSize.md, FontWeight.w700, height: 1.3),
      titleLarge: _s(c.text, MtFontSize.md, FontWeight.w700, height: 1.3),
      titleMedium: _s(c.text, MtFontSize.base, FontWeight.w500, height: 1.4),
      titleSmall: _s(c.text, MtFontSize.sm, FontWeight.w500, height: 1.4),
      bodyLarge: _s(c.text, MtFontSize.base, FontWeight.w400),
      bodyMedium: _s(c.text, MtFontSize.base, FontWeight.w400),
      bodySmall: _s(c.textDim, MtFontSize.sm, FontWeight.w400),
      labelLarge: _s(
        c.text,
        MtFontSize.base,
        FontWeight.w500,
        height: 1.3,
        spacing: 0.32,
      ),
      labelMedium: _s(c.text, MtFontSize.sm, FontWeight.w500, height: 1.3),
      labelSmall: _s(
        c.accent,
        MtFontSize.sm,
        FontWeight.w500,
        height: 1.3,
        spacing: 1.82,
      ),
    );
  }
}
