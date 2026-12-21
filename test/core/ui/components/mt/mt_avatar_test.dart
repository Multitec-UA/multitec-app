import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('MtAvatar', () {
    testWidgets('no photo is a silhouette, never an initial', (tester) async {
      await tester.pumpMt(
        Center(
          child: MtAvatar(semanticLabel: 'Tu perfil: Lucía', onTap: () {}),
        ),
      );
      expect(
        find.byKey(const ValueKey('mt-avatar-silhouette')),
        findsOneWidget,
      );
      expect(find.text('L'), findsNothing);
      // Audit D2 N2: a 40x44 hexagon with a 48x48 target.
      final size = tester.getSize(find.byType(MtAvatar));
      expect(size.width >= 48 && size.height >= 48, isTrue);
    });
  });
}
