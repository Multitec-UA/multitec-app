import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';
import 'pump_mt.dart';

Future<BuildContext> pumpContext(WidgetTester tester) async {
  late BuildContext context;

  await tester.pumpApp(
    Builder(
      builder: (ctx) {
        context = ctx;
        return const SizedBox();
      },
    ),
  );

  return context;
}

/// Builds the widget inside the app's theme and l10n and gives it to [check].
Future<void> withContext(
  WidgetTester tester,
  void Function(BuildContext context) check, {
  Locale locale = const Locale('es'),
}) async {
  await tester.pumpMt(
    Builder(
      builder: (context) {
        check(context);
        return const SizedBox.shrink();
      },
    ),
    locale: locale,
  );
}
