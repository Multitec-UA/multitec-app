import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

String _state(DemoScenario s) => switch (s) {
  DemoScenario.pendingApproval => 'pendingApproval',
  DemoScenario.notMember => 'notMember',
  DemoScenario.noAutoRenew => 'noAutoRenew',
  DemoScenario.junta => 'active',
  _ => s.name,
};

void main() {
  Future<void> pumpCards(
    WidgetTester tester,
    DemoScenario scenario, {
    Brightness brightness = Brightness.light,
  }) async {
    final kit = TestKit(scenario);
    addTearDown(kit.dispose);
    final membership = (await kit.repo.getMembership()).tryGetSuccess()!;
    await tester.pumpMt(
      Scaffold(
        body: SingleChildScrollView(
          child: FeeSubscriptionCard(
            membership: membership,
            now: testNow,
            nav: PlanesNavigation.none(),
          ),
        ),
      ),
      brightness: brightness,
    );
  }

  testWidgets('failed payment ring says it counts paid days', (tester) async {
    final kit = TestKit(DemoScenario.feePaymentFailed);
    addTearDown(kit.dispose);
    final m = (await kit.repo.getMembership()).tryGetSuccess()!;
    await tester.pumpMt(
      Scaffold(
        body: FeeSubscriptionCard(
          membership: m,
          now: testNow,
          nav: PlanesNavigation.none(),
        ),
      ),
    );
    expect(find.text('DÍAS DE CUOTA PAGADA'), findsOneWidget);
  });

  // R2-functional 8: paid more than a year ahead, no year strip.
  testWidgets('no year strip for a fee paid more than a year ahead', (
    tester,
  ) async {
    MembershipSubscription fee(DateTime until) => MembershipSubscription(
      state: MembershipState.active,
      amountCents: 1200,
      currency: 'EUR',
      paidUntil: until,
      autoRenew: true,
    );
    Future<void> pump(DateTime until) => tester.pumpMt(
      Scaffold(
        body: SingleChildScrollView(
          child: FeeSubscriptionCard(
            membership: fee(until),
            now: testNow,
            nav: PlanesNavigation.none(),
            manage: true,
          ),
        ),
      ),
    );
    await pump(DateTime(2028, 10, 21));
    expect(find.byType(MtYearHexStrip), findsNothing);
    await pump(DateTime(2027, 6));
    expect(find.byType(MtYearHexStrip), findsOneWidget);
  });
  group('flagged-off actions have no button', () {
    testWidgets('fee card: no "Actualizar tarjeta" without the portal', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.feePaymentFailed);
      addTearDown(kit.dispose);
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      await tester.pumpMt(
        ServerFeaturesScope(
          features: ServerFeatures.none(),
          child: Scaffold(
            body: SingleChildScrollView(
              child: FeeSubscriptionCard(
                membership: m,
                now: testNow,
                nav: PlanesNavigation.none(),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Actualizar tarjeta'), findsNothing);
    });
  });
  group('failed payments', () {
    testWidgets('fee: alarm pill, generic hint, no invented date', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.feePaymentFailed);
      addTearDown(kit.dispose);
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.paymentFailed);
      expect(m.graceUntil, isNull);
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: FeeSubscriptionCard(
              membership: m,
              now: testNow,
              nav: PlanesNavigation.none(),
            ),
          ),
        ),
      );
      expect(find.text('COBRO FALLIDO'), findsOneWidget);
      expect(
        find.text('Actualiza tu tarjeta para no perder la cuota.'),
        findsOneWidget,
      );
      expect(find.text('Actualizar tarjeta'), findsOneWidget);
    });

    testWidgets('fee: shows the date only when the API gives one', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.feePaymentFailed);
      addTearDown(kit.dispose);
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: FeeSubscriptionCard(
              membership: m.copyWith(graceUntil: DateTime(2026, 12, 24)),
              now: testNow,
              nav: PlanesNavigation.none(),
            ),
          ),
        ),
      );
      expect(find.textContaining('antes del'), findsOneWidget);
    });
  });

  group('fee card', () {
    final expected =
        <DemoScenario, ({String status, String button, bool alarm})>{
          DemoScenario.active: (
            status: 'PAGADA',
            button: 'Gestionar cuota',
            alarm: false,
          ),
          DemoScenario.expiring: (
            status: 'CADUCA EN 12 D',
            button: 'Renovar',
            alarm: true,
          ),
          DemoScenario.expired: (
            status: 'CADUCADA',
            button: 'Volver a ser socio',
            alarm: true,
          ),
          DemoScenario.pendingApproval: (
            status: 'PENDIENTE',
            button: 'Ver mi solicitud',
            alarm: false,
          ),
          DemoScenario.noAutoRenew: (
            status: 'PAGADA',
            button: 'Reactivar renovación',
            alarm: false,
          ),
          DemoScenario.notMember: (
            status: 'SIN CUOTA',
            button: 'Únete a Multitec',
            alarm: false,
          ),
        };
    for (final e in expected.entries) {
      testWidgets('${e.key.name}: ${e.value.status} and ${e.value.button}', (
        tester,
      ) async {
        await pumpCards(tester, e.key);
        expect(
          find.byKey(ValueKey('fee-card-${_state(e.key)}')),
          findsOneWidget,
        );
        expect(find.text(e.value.status), findsOneWidget);
        expect(find.text(e.value.button), findsOneWidget);
      });
    }

    testWidgets('active card says the paid date and the unit "días de cuota"', (
      tester,
    ) async {
      await pumpCards(tester, DemoScenario.active);
      expect(find.textContaining('Pagada hasta el'), findsOneWidget);
      expect(find.text('DÍAS DE CUOTA'), findsOneWidget);
      expect(find.text('165'), findsOneWidget);
    });

    testWidgets('renders in dark theme', (tester) async {
      await pumpCards(
        tester,
        DemoScenario.expiring,
        brightness: Brightness.dark,
      );
      expect(find.text('Renovar'), findsOneWidget);
    });
  });
}
