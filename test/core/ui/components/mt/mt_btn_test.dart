import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../../helpers/sized_app.dart';

void main() {
  group('MtBtn', () {
    Future<Size> btnSize(WidgetTester tester, double width) async {
      size(tester, width, 800);
      await pumpInApp(
        tester,
        Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MtBtn(label: 'Gestionar cuota', onPressed: () {}, expand: true),
            ],
          ),
        ),
      );
      return tester.getSize(find.byType(Material).last);
    }

    testWidgets('phone: full width', (tester) async {
      expect((await btnSize(tester, 390)).width, 390);
    });

    for (final w in [1024.0, 1280.0, 1920.0]) {
      testWidgets('desktop $w: intrinsic, 160 to 360', (tester) async {
        final s = await btnSize(tester, w);
        expect(s.width, greaterThanOrEqualTo(160));
        expect(s.width, lessThanOrEqualTo(360));
      });
    }
  });
}
