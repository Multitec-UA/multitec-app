import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';

import '../../../helpers/sized_app.dart';

void main() {
  group('showMtSheet', () {
    Future<void> open(WidgetTester tester, double w) async {
      size(tester, w, 900);
      await pumpInApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMtSheet<void>(
                context,
                builder: (_) => const Text('contenido'),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('phone: a bottom sheet', (tester) async {
      await open(tester, 390);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('desktop: a centred dialog, never wider than 480', (
      tester,
    ) async {
      await open(tester, 1440);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(box.width, lessThanOrEqualTo(480));
    });
  });
}
