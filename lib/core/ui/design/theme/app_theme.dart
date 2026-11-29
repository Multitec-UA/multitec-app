import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/design/theme/app_colors.dart';
import 'package:multitec_app/core/ui/design/theme/app_colors_extension.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

const lightColors = LightColors();
const darkColors = DarkColors();

final ThemeData themeLight = buildMtTheme(Brightness.light);
final ThemeData themeDark = buildMtTheme(Brightness.dark);

/// One theme builder for both brightnesses, derived from the design tokens.
ThemeData buildMtTheme(Brightness brightness) {
  final c = MtColors.of(brightness);
  const spacing = MtSpacing.base;
  const shape = MtShape.base;
  final isLight = brightness == Brightness.light;
  final textTheme = MtTypography.textTheme(c);
  final rBorder = shape.radius;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    tertiary: MtPalette.gris,
    error: c.accent,
    onError: c.onAccent,
    surface: c.ink,
    onSurface: c.text,
    onSurfaceVariant: c.textDim,
    outline: c.line,
    outlineVariant: c.line,
    surfaceContainerLowest: c.inkRaised,
    surfaceContainerLow: c.inkRaised,
    surfaceContainer: c.ink,
    surfaceContainerHigh: c.inkSunken,
    surfaceContainerHighest: c.inkSunken,
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: rBorder);
  final buttonText = textTheme.labelLarge;
  final minSize = Size(spacing.tap, spacing.tap);
  final buttonPadding = EdgeInsets.symmetric(horizontal: spacing.s5);

  ButtonStyle filled() => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(minSize),
    padding: WidgetStatePropertyAll(buttonPadding),
    shape: WidgetStatePropertyAll(buttonShape),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: WidgetStatePropertyAll(buttonText),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? c.textDim : c.onAccent,
    ),
    backgroundColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return c.inkSunken;
      if (s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)) {
        return c.accentHover;
      }
      return c.accent;
    }),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ink,
    fontFamily: MtTypography.family,
    textTheme: textTheme,
    extensions: <ThemeExtension<dynamic>>[
      c,
      spacing,
      shape,
      if (isLight) AppColorsTheme.light else AppColorsTheme.dark,
    ],
    splashFactory: NoSplash.splashFactory,
    // Desktop browsers default to the compact density, which takes 8 px off
    // every button: keep the 44 px touch size everywhere (laptops with touch
    // screens too).
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.ink.withValues(alpha: 0.92),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: c.text,
      titleTextStyle: textTheme.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Colors.transparent,
      indicatorShape: const MtHexagon(),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => textTheme.labelMedium?.copyWith(
          color: s.contains(WidgetState.selected) ? c.accent : c.textDim,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? c.accent : c.textDim,
        ),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      backgroundColor: c.ink,
      elevation: 0,
      selectedItemColor: c.accent,
      unselectedItemColor: c.textDim,
      showUnselectedLabels: true,
      showSelectedLabels: true,
    ),
    filledButtonTheme: FilledButtonThemeData(style: filled()),
    elevatedButtonTheme: ElevatedButtonThemeData(style: filled()),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: minSize,
        padding: buttonPadding,
        side: BorderSide(color: c.accent, width: 2),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: minSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: c.inkRaised,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: shape.radiusXl,
        side: BorderSide(color: c.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.inkRaised,
      contentPadding: EdgeInsets.all(spacing.s4),
      border: OutlineInputBorder(
        borderRadius: rBorder,
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: rBorder,
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: rBorder,
        borderSide: BorderSide(color: c.accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: rBorder,
        borderSide: BorderSide(color: c.warnText, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: rBorder,
        borderSide: BorderSide(color: c.warnText, width: 2),
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(color: c.textDim),
      labelStyle: textTheme.bodySmall,
      floatingLabelStyle: textTheme.bodySmall?.copyWith(color: c.accent),
      errorStyle: textTheme.bodySmall?.copyWith(color: c.warnText),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: spacing.s4),
      minVerticalPadding: spacing.s2,
      shape: RoundedRectangleBorder(borderRadius: rBorder),
      tileColor: c.inkRaised,
      selectedTileColor: c.accent.withValues(alpha: 0.1),
      iconColor: c.textDim,
      textColor: c.text,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.bodySmall,
    ),
    dialogTheme: DialogThemeData(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: c.inkRaised,
      shape: RoundedRectangleBorder(
        borderRadius: shape.radiusXl,
        side: BorderSide(color: c.line),
      ),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: c.inkRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(shape.rXl)),
        side: BorderSide(color: c.line),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: rBorder),
      behavior: SnackBarBehavior.floating,
      backgroundColor: isLight ? MtPalette.gris5 : MtPalette.gris1,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: isLight ? MtPalette.gris1 : MtPalette.gris5,
      ),
      actionTextColor: isLight ? MtPalette.rojo1 : MtPalette.rojo,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
