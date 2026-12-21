import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/join_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  testWidgets('screens with no feed do not print Actualizado', (tester) async {
    final kit = TestKit(DemoScenario.notMember);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      const JoinScreen(),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    await tester.scrollTo(find.text('Voz y voto en asambleas'));
    expect(find.textContaining('Actualizado'), findsNothing);

    final kit2 = TestKit(DemoScenario.expiring);
    addTearDown(kit2.dispose);
    await kit2.subscriptions.load();
    final renewal = kit2.renewal();
    addTearDown(renewal.close);
    await renewal.loadQuote();
    await tester.pumpMt(
      const RenewScreen(clock: testClock),
      providers: [
        BlocProvider.value(value: kit2.subscriptions),
        BlocProvider.value(value: renewal),
      ],
    );
    expect(find.textContaining('Actualizado'), findsNothing);
  });
}
