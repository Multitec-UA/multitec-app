import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Row hover fill (DESKTOP.md §9): Gris 1 on a white card, Gris 4 at 40 %
/// on a dark one.
Color mtHoverFill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? MtPalette.gris4.withValues(alpha: 0.4)
    : MtPalette.gris1;
