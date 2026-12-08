import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('renew', () {
    testWidgets('shows the new date and keeps the days', (tester) async {
      final kit = TestKit(DemoScenario.expiring);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final renewal = kit.renewal();
      addTearDown(renewal.close);
      await renewal.loadQuote();
      await tester.pumpMt(
        const RenewScreen(clock: testClock),
        providers: [
          subscriptionsProvider(kit),
          BlocProvider<RenewalCubit>.value(value: renewal),
        ],
      );
      // Expiring in 12 days (10 Dec 2026): the new year ends 10 Dec 2027.
      expect(find.textContaining('10 dic 2027'), findsWidgets);
      expect(find.text('NO PIERDES DÍAS'), findsOneWidget);
      expect(find.textContaining('Continuar al pago'), findsOneWidget);
    });

    testWidgets('an auto-renewing fee gets "nothing to do" and no pay button', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final renewal = kit.renewal();
      addTearDown(renewal.close);
      await tester.pumpMt(
        const RenewScreen(clock: testClock),
        providers: [
          subscriptionsProvider(kit),
          BlocProvider<RenewalCubit>.value(value: renewal),
        ],
      );
      expect(find.text('NADA QUE HACER'), findsOneWidget);
      expect(find.textContaining('Continuar al pago'), findsNothing);
    });
  });
}
