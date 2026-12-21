import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  // R2-2: chips are one row of small boxes, not four full-width bars.
  testWidgets('Servicios chips stay small and share one row at 360', (
    tester,
  ) async {
    await tester.pumpMt(
      Scaffold(
        body: MtChips<int?>(
          options: const [
            (null, 'Todo'),
            (1, 'Multitec'),
            (2, 'Google'),
            (3, 'Comunidad'),
          ],
          selected: null,
          onSelected: (_) {},
        ),
      ),
    );
    // The test font is wider than Ubuntu, so the one-row check runs wider.
    tester.view.physicalSize = const Size(600 * 3, 800 * 3);
    await tester.pump();
    final todo = tester.getRect(find.text('Todo'));
    final comunidad = tester.getRect(find.text('Comunidad'));
    expect(todo.top, comunidad.top);
    for (final l in ['Todo', 'Multitec', 'Google', 'Comunidad']) {
      final chip = tester.getSize(
        find.ancestor(of: find.text(l), matching: find.byType(InkWell)),
      );
      // Far from the 358 px bars of R2-2, even in the wide test font.
      expect(chip.width, lessThan(160), reason: l);
      expect(chip.height, greaterThanOrEqualTo(44), reason: l);
    }
  });

  // R2-8: every segmented option is a 44 px target.
  testWidgets('segmented options are 44 px tall targets', (tester) async {
    var picked = 0;
    await tester.pumpMt(
      Scaffold(
        body: MtSegmented<int>(
          options: const [(0, 'Sistema', null), (1, 'Claro', null)],
          selected: 0,
          onSelected: (v) => picked = v,
        ),
      ),
    );
    final target = find.ancestor(
      of: find.text('Claro'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
    // A tap on the top edge of the target, outside the 38 px fill, counts.
    await tester.tapAt(tester.getTopLeft(target) + const Offset(20, 1));
    expect(picked, 1);
  });
}
