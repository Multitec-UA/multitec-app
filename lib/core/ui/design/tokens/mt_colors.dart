import 'package:flutter/material.dart';

/// Brand palette of the Multitec brandbook (p.20). No hex outside this list.
abstract final class MtPalette {
  static const Color rojo = Color(0xFFA30006);
  static const Color rojo1 = Color(0xFFFF3A41);
  static const Color rojo2 = Color(0xFFFF0009);
  static const Color rojo3 = Color(0xFFDB0008);
  static const Color rojo4 = Color(0xFF630004);
  static const Color rojo5 = Color(0xFF330002);
  static const Color gris = Color(0xFFBCBFBE);
  static const Color gris1 = Color(0xFFF6F6F6);
  static const Color gris2 = Color(0xFFDEE5E5);
  static const Color gris3 = Color(0xFF7C8484);
  static const Color gris4 = Color(0xFF505353);
  static const Color gris5 = Color(0xFF1E2121);
  static const Color blanco = Color(0xFFFFFFFF);

  /// Hover of a Rojo 1 button with a Rojo 5 label (dark theme, the Claude
  /// band): Rojo 1 with 24 % Blanco, a tint of a brand colour, not a new
  /// hue. A darker red (Rojo 3, Rojo 4) under that dark label drops the
  /// contrast to 3.6 and 1.3 (R4-desktop 1); this one keeps it at 6.7.
  static const Color rojo1Tint = Color(0xFFFF696F);
}

/// Semantic colours of the app, light and dark (03-design-language 12.1).
@immutable
class MtColors extends ThemeExtension<MtColors> {
  const MtColors({
    required this.ink,
    required this.inkRaised,
    required this.inkSunken,
    required this.line,
    required this.text,
    required this.textDim,
    required this.accent,
    required this.onAccent,
    required this.accentHover,
    required this.warnText,
    required this.stateOff,
    required this.darkBand,
    required this.darkBandAccent,
  });

  final Color ink;
  final Color inkRaised;
  final Color inkSunken;
  final Color line;
  final Color text;
  final Color textDim;
  final Color accent;
  final Color onAccent;
  final Color accentHover;
  final Color warnText;
  final Color stateOff;
  final Color darkBand;
  final Color darkBandAccent;

  static const MtColors light = MtColors(
    ink: MtPalette.gris1,
    inkRaised: MtPalette.blanco,
    inkSunken: MtPalette.gris2,
    line: MtPalette.gris2,
    text: MtPalette.gris5,
    textDim: MtPalette.gris4,
    accent: MtPalette.rojo,
    onAccent: MtPalette.blanco,
    accentHover: MtPalette.rojo4,
    warnText: MtPalette.rojo,
    stateOff: MtPalette.gris3,
    darkBand: MtPalette.gris5,
    darkBandAccent: MtPalette.rojo1,
  );

  static const MtColors dark = MtColors(
    ink: MtPalette.gris5,
    inkRaised: MtPalette.gris5,
    inkSunken: MtPalette.gris5,
    line: MtPalette.gris4,
    text: MtPalette.gris1,
    textDim: MtPalette.gris,
    accent: MtPalette.rojo1,
    onAccent: MtPalette.rojo5,
    accentHover: MtPalette.rojo1Tint,
    warnText: MtPalette.rojo1,
    stateOff: MtPalette.gris3,
    darkBand: MtPalette.gris5,
    darkBandAccent: MtPalette.rojo1,
  );

  /// A sunken fill that always differs from a card: a bar track, the hover
  /// of a line button, a photo still loading. In dark `inkSunken` is the
  /// card colour (Gris 5), so those three vanished (R5-desktop 1); there it
  /// is Gris 4 at 40 % over the card, the row hover of DESKTOP.md §9, made
  /// opaque. `inkSunken` itself keeps its value: Material's containers and
  /// the phone screens read it.
  Color get sunkenFill => inkSunken == inkRaised
      ? Color.alphaBlend(MtPalette.gris4.withValues(alpha: 0.4), inkRaised)
      : inkSunken;

  static MtColors of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  @override
  MtColors copyWith({
    Color? ink,
    Color? inkRaised,
    Color? inkSunken,
    Color? line,
    Color? text,
    Color? textDim,
    Color? accent,
    Color? onAccent,
    Color? accentHover,
    Color? warnText,
    Color? stateOff,
    Color? darkBand,
    Color? darkBandAccent,
  }) {
    return MtColors(
      ink: ink ?? this.ink,
      inkRaised: inkRaised ?? this.inkRaised,
      inkSunken: inkSunken ?? this.inkSunken,
      line: line ?? this.line,
      text: text ?? this.text,
      textDim: textDim ?? this.textDim,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentHover: accentHover ?? this.accentHover,
      warnText: warnText ?? this.warnText,
      stateOff: stateOff ?? this.stateOff,
      darkBand: darkBand ?? this.darkBand,
      darkBandAccent: darkBandAccent ?? this.darkBandAccent,
    );
  }

  @override
  MtColors lerp(ThemeExtension<MtColors>? other, double t) {
    if (other is! MtColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return MtColors(
      ink: mix(ink, other.ink),
      inkRaised: mix(inkRaised, other.inkRaised),
      inkSunken: mix(inkSunken, other.inkSunken),
      line: mix(line, other.line),
      text: mix(text, other.text),
      textDim: mix(textDim, other.textDim),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentHover: mix(accentHover, other.accentHover),
      warnText: mix(warnText, other.warnText),
      stateOff: mix(stateOff, other.stateOff),
      darkBand: mix(darkBand, other.darkBand),
      darkBandAccent: mix(darkBandAccent, other.darkBandAccent),
    );
  }
}
