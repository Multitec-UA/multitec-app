import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';

/// A [w] x [h] logical-pixel surface (device pixel ratio 1), reset after the
/// test. Desktop and breakpoint tests use it.
void size(WidgetTester tester, double w, double h) {
  tester.view
    ..physicalSize = Size(w, h)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [home] in the app's light theme (or [theme]) with Spanish l10n.
Widget app(Widget home, {ThemeData? theme}) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: theme ?? themeLight,
  home: home,
);

/// Pumps [home] inside [app].
Future<void> pumpInApp(WidgetTester tester, Widget home) =>
    tester.pumpWidget(app(home));
