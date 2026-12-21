import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('MtSwitch', () {
    for (final on in [false, true]) {
      testWidgets(
        'thumb keeps 5 px clear on every side, ${on ? 'on' : 'off'}',
        (tester) async {
          await tester.pumpMt(
            Center(
              child: MtSwitch(value: on, onChanged: (_) {}, label: 'Avisos'),
            ),
          );
          await tester.pumpAndSettle();
          final track = tester.getRect(
            find.byKey(const ValueKey('mt-switch-track')),
          );
          final thumb = tester.getRect(
            find.byKey(const ValueKey('mt-switch-thumb')),
          );
          expect(track.size, const Size(52, 32));
          expect(thumb.size, const Size(24, 22));
          expect(thumb.left - track.left, on ? 23 : 5);
          expect(track.right - thumb.right, on ? 5 : 23);
          expect(thumb.top - track.top, 5);
          expect(track.bottom - thumb.bottom, 5);
          final size = tester.getSize(find.byType(MtSwitch));
          expect(size.width >= 60 && size.height >= 48, isTrue);
        },
      );
    }

    testWidgets('says its state to a screen reader and toggles', (
      tester,
    ) async {
      var v = false;
      await tester.pumpMt(
        StatefulBuilder(
          builder: (context, set) => Center(
            child: MtSwitch(
              value: v,
              onChanged: (x) => set(() => v = x),
              label: 'Avisos de Claude',
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(MtSwitch)),
        matchesSemantics(
          label: 'Avisos de Claude',
          hasToggledState: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await tester.tap(find.byType(MtSwitch));
      await tester.pumpAndSettle();
      expect(v, isTrue);
    });
  });
}
