import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/tokens/mt_colors.dart';

/// Legacy colour API kept so existing widgets keep working. New code uses
/// `MtColors` (`context.mtColors`). Values derive from the new tokens.
abstract class AppColors {
  const AppColors();

  Color get primary10;
  Color get primary20;
  Color get primary30;
  Color get primary40;
  Color get primaryBase;
  Color get primary60;
  Color get primary70;

  Color get secondary;

  Color get background;
  Color get surface;
  Color get textPrimary;
  Color get textSecondary;

  Color get error;
  Color get warning;
  Color get success;
  Color get info;

  Color get gray10;
  Color get gray20;
  Color get gray30;
  Color get gray40;
  Color get gray50;
}

class _TokenColors extends AppColors {
  const _TokenColors(this._c);

  final MtColors _c;

  @override
  Color get primary10 => const Color(0xFFFF9CA0);
  @override
  Color get primary20 => MtPalette.rojo1;
  @override
  Color get primary30 => MtPalette.rojo2;
  @override
  Color get primary40 => MtPalette.rojo3;
  @override
  Color get primaryBase => _c.accent;
  @override
  Color get primary60 => MtPalette.rojo4;
  @override
  Color get primary70 => MtPalette.rojo5;

  @override
  Color get secondary => MtPalette.gris;

  @override
  Color get background => _c.ink;
  @override
  Color get surface => _c.inkRaised;
  @override
  Color get textPrimary => _c.text;
  @override
  Color get textSecondary => _c.textDim;

  // The brand has one accent and no traffic-light colours: danger is the red.
  @override
  Color get error => _c.accent;
  @override
  Color get warning => _c.accent;
  @override
  Color get success => _c.text;
  @override
  Color get info => _c.textDim;

  @override
  Color get gray10 => _c.ink;
  @override
  Color get gray20 => _c.line;
  @override
  Color get gray30 => MtPalette.gris3;
  @override
  Color get gray40 => _c.textDim;
  @override
  Color get gray50 => _c.text;
}

class LightColors extends _TokenColors {
  const LightColors() : super(MtColors.light);
}

class DarkColors extends _TokenColors {
  const DarkColors() : super(MtColors.dark);
}
