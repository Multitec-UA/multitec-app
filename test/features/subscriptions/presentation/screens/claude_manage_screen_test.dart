import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/web_visitor.dart';

void main() {
  group('Claude manage', () {
    Future<TestKit> pumpManage(WidgetTester tester, DemoClaude kind) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = kind;
      await kit.subscriptions.load();
      await tester.pumpMt(
        ClaudeAccountsEffects(
          child: ClaudeManageScreen(onAdd: () {}, onChoose: () {}),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: kit.claudeAccounts()),
        ],
      );
      return kit;
    }

    testWidgets('one card per account, each with its actions', (tester) async {
      await pumpManage(tester, DemoClaude.two);
      expect(find.text('2 cuentas de Claude'), findsOneWidget);
      // Each card carries its own actions (the list builds lazily, so each
      // card is checked where it is).
      await tester.scrollTo(find.text('Tarjeta y recibos').first);
      expect(find.text('Tarjeta y recibos'), findsWidgets);
      await tester.scrollTo(find.textContaining('Multitecua-Teams, cobra'));
      await tester.scrollTo(find.text('Cancelar esta cuenta').last);
      expect(find.text('Cancelar esta cuenta'), findsWidgets);
    });

    testWidgets('upgrade advice only for a member with an Estándar (N1)', (
      tester,
    ) async {
      await pumpManage(tester, DemoClaude.requested);
      expect(find.text('Tu cuenta de Claude'), findsOneWidget);
      await tester.scrollTo(find.text('SOLICITADA'));
      expect(find.text('SOLICITADA'), findsOneWidget);
      await tester.scrollTo(find.textContaining('suscripción distinta'));
      expect(find.textContaining('Para pasar de Estándar'), findsNothing);
    });

    testWidgets('cancelling one account touches only that one', (tester) async {
      final kit = await pumpManage(tester, DemoClaude.two);
      await tester.scrollTo(find.text('Cancelar esta cuenta').last);
      await tester.tap(find.text('Cancelar esta cuenta').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancelar esta cuenta'));
      await tester.pumpAndSettle();
      final c = kit.subscriptions.state.claude!;
      expect(c.byId('sub_demoE2')!.isCancelling, isTrue);
      expect(c.byId('sub_demoP1')!.isCancelling, isFalse);
    });
  });

  // R3-design 2 / R3-functional 3: a visitor on the Claude screens reads
  // why and has a way on.
  group('Claude as a visitor', () {
    testWidgets('/seat: the band sells both and offers to join', (
      tester,
    ) async {
      final subs = await visitorCubit();
      var joined = 0;
      await tester.pumpMt(
        ClaudeManageScreen(
          onAdd: () {},
          onChoose: () {},
          onJoin: () => joined++,
        ),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: visitorActions()),
        ],
      );
      await tester.pump();
      expect(
        find.text(
          'Las cuentas de Claude son para socios. Hazte socio primero.',
        ),
        findsOneWidget,
      );
      await tester.scrollTo(find.text('Únete a Multitec'));
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });
  });
}
