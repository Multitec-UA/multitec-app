import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  testWidgets('filter chips fade at the right edge', (tester) async {
    await tester.pumpMt(
      Scaffold(
        body: MtFilterBar<int>(
          options: [for (var i = 0; i < 8; i++) (i, 'Opción $i')],
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.byType(ShaderMask), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(-400, 0));
    await tester.pump();
    expect(find.text('Opción 0'), findsNothing);
  });
}
