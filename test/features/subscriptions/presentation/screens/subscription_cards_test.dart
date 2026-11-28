import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  Future<void> pumpCards(
    WidgetTester tester,
    DemoScenario scenario, {
    ClaudeSeat? seatOverride,
    Brightness brightness = Brightness.light,
  }) async {
    final kit = TestKit(scenario);
    addTearDown(kit.dispose);
    final membership = (await kit.repo.getMembership()).tryGetSuccess()!;
    final seat =
        seatOverride ?? (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
    await tester.pumpMt(
      Scaffold(
        body: SingleChildScrollView(
          child: SubscriptionsOverview(
            membership: membership,
            seat: seat,
            now: testNow,
            nav: PlanesNavigation.none(),
          ),
        ),
      ),
      brightness: brightness,
    );
  }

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

  group('seat card', () {
    final expected = <DemoScenario, ({String status, String? button})>{
      DemoScenario.active: (status: 'ACTIVA', button: 'Gestionar plaza'),
      DemoScenario.pendingApproval: (status: 'SOLICITADA', button: null),
      DemoScenario.expiring: (status: 'SE CANCELA', button: 'Gestionar plaza'),
      DemoScenario.expired: (status: 'CANCELADA', button: 'Pedir plaza'),
      DemoScenario.notMember: (status: 'SIN PLAZA', button: 'Pedir plaza'),
    };
    for (final e in expected.entries) {
      testWidgets('${e.key.name}: ${e.value.status}', (tester) async {
        await pumpCards(tester, e.key);
        expect(find.text(e.value.status), findsOneWidget);
        if (e.value.button != null) {
          expect(find.text(e.value.button!), findsOneWidget);
        }
      });
    }

    testWidgets('active seat on the charge day says it is charged today', (
      tester,
    ) async {
      await pumpCards(tester, DemoScenario.active);
      // 28 Nov 2026 is the charge day itself.
      expect(find.text('se cobra'), findsOneWidget);
      expect(find.textContaining('Cobro de'), findsOneWidget);
    });

    testWidgets('full programme says so and offers the waitlist', (
      tester,
    ) async {
      await pumpCards(
        tester,
        DemoScenario.notMember,
        seatOverride: const ClaudeSeat(
          state: ClaudeSeatState.none,
          capacity: ProgrammeCapacity(free: 0, total: 150),
          currency: 'EUR',
        ),
      );
      expect(find.text('COMPLETO'), findsOneWidget);
      // The full programme offers the waitlist instead of a dead button.
      expect(
        find.widgetWithText(FilledButton, 'Avisarme cuando haya plaza'),
        findsOneWidget,
      );
    });
  });
}

String _state(DemoScenario s) => switch (s) {
  DemoScenario.pendingApproval => 'pendingApproval',
  DemoScenario.notMember => 'notMember',
  DemoScenario.noAutoRenew => 'noAutoRenew',
  DemoScenario.junta => 'active',
  _ => s.name,
};
