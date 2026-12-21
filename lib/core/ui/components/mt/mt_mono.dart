import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Amounts in Martian Mono (bundled bold), tabular figures.
TextStyle mtMono(Color color, double size, {FontWeight w = FontWeight.w700}) =>
    TextStyle(
      fontFamily: MtTypography.mono,
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: -0.02 * size,
      fontFeatures: MtTypography.tabularFigures,
      height: 1.2,
    );
