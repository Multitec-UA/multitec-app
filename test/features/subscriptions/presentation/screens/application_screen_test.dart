import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/application_screen.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('waitlist and application outcomes', () {
    Future<void> pumpApplication(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        const ApplicationScreen(),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
    }

    testWidgets('pending says how many hours are left', (tester) async {
      await pumpApplication(tester, DemoScenario.pendingApproval);
      expect(find.text('Quedan unas 36 h.'), findsOneWidget);
    });

    testWidgets('rejected says the payment goes back', (tester) async {
      await pumpApplication(tester, DemoScenario.applicationRejected);
      expect(find.text('La junta no aprobó tu alta'), findsOneWidget);
      expect(find.textContaining('se devolverá a tu tarjeta'), findsOneWidget);
    });

    testWidgets('refunded says so', (tester) async {
      await pumpApplication(tester, DemoScenario.applicationRefunded);
      expect(find.text('Pago devuelto'), findsOneWidget);
    });

    testWidgets('approved shows a finished timeline', (tester) async {
      await pumpApplication(tester, DemoScenario.active);
      expect(find.text('TU ALTA FUE APROBADA'), findsOneWidget);
    });
  });
}
