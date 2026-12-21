import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/visitors_only.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  // R2-11: a member who opens /join or /application lands on the fee.
  group('visitor-only pages', () {
    Future<int> pump(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      var sent = 0;
      await tester.pumpMt(
        VisitorsOnly(onMember: () => sent++, child: const Text('JOIN')),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      await tester.pump();
      return sent;
    }

    testWidgets('a member is sent on, once', (tester) async {
      expect(await pump(tester, DemoScenario.active), 1);
      expect(find.text('JOIN'), findsNothing);
    });

    testWidgets('a visitor stays', (tester) async {
      expect(await pump(tester, DemoScenario.notMember), 0);
      expect(find.text('JOIN'), findsOneWidget);
    });
  });
}
