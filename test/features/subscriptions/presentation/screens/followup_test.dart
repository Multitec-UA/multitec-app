import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_cancel_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

ClaudeSeat _seat({
  ClaudeSeatState state = ClaudeSeatState.active,
  DateTime? charge,
  DateTime? grace,
}) => ClaudeSeat(
  state: state,
  capacity: const ProgrammeCapacity(free: 23, total: 150),
  currency: 'EUR',
  monthlyPriceCents: 4500,
  nextChargeAt: charge,
  graceUntil: grace,
);

void main() {
  Future<void> pumpSeat(
    WidgetTester tester,
    ClaudeSeat seat,
    DateTime now, {
    bool isMember = true,
  }) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    final m = (await kit.repo.getMembership()).tryGetSuccess()!;
    await tester.pumpMt(
      Scaffold(
        body: SingleChildScrollView(
          child: SubscriptionsOverview(
            membership: m,
            seat: seat,
            now: now,
            nav: PlanesNavigation.none(),
            isMember: isMember,
          ),
        ),
      ),
    );
  }

  group('seat countdown', () {
    final charge = DateTime(2026, 11, 28);

    testWidgets('on day 28 says Hoy and se cobra hoy, strip full', (
      tester,
    ) async {
      await pumpSeat(tester, _seat(charge: charge), DateTime(2026, 11, 28, 10));
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('se cobra'), findsOneWidget);
      expect(find.textContaining('días al cobro'), findsNothing);
      final strip = tester.widget<MtTickStrip>(find.byType(MtTickStrip));
      expect(strip.remaining, strip.total);
    });

    testWidgets('on day 27 says 1 día al cobro, one tick', (tester) async {
      await pumpSeat(tester, _seat(charge: charge), DateTime(2026, 11, 27, 10));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('día al cobro'), findsOneWidget);
      expect(find.text('Hoy'), findsNothing);
      final strip = tester.widget<MtTickStrip>(find.byType(MtTickStrip));
      expect(strip.remaining, 1);
    });

    testWidgets('on day 20 says 8 días al cobro', (tester) async {
      await pumpSeat(tester, _seat(charge: charge), DateTime(2026, 11, 20, 10));
      expect(find.text('8'), findsOneWidget);
      expect(find.text('días al cobro'), findsOneWidget);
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

    testWidgets('seat: scenario gives payment failed without a date', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.seatPaymentFailed);
      addTearDown(kit.dispose);
      final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
      expect(seat.state, ClaudeSeatState.paymentFailed);
      expect(seat.graceUntil, isNull);
      await pumpSeat(tester, seat, testNow);
      expect(find.text('COBRO FALLIDO'), findsOneWidget);
      expect(
        find.text('Actualiza tu tarjeta para no perder la plaza.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('a visitor is sent to join before asking for a seat', (
    tester,
  ) async {
    await pumpSeat(
      tester,
      _seat(state: ClaudeSeatState.none),
      testNow,
      isMember: false,
    );
    expect(find.text('Hazte socio para pedir plaza'), findsOneWidget);
    expect(find.text('Pedir plaza'), findsNothing);
  });

  testWidgets('demo programme has 150 places and a believable count', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
    expect(seat.capacity.total, 150);
    expect(seat.capacity.free, 23);
    await pumpSeat(tester, seat, testNow);
    expect(find.textContaining('Quedan 23\u00A0plazas'), findsOneWidget);
  });

  group('resume and reason', () {
    testWidgets(
      'the reason picked goes to the repository and Reactivar shows once',
      (tester) async {
        final kit = TestKit(DemoScenario.active);
        addTearDown(kit.dispose);
        await kit.subscriptions.load();
        final cancel = kit.cancellation();
        addTearDown(cancel.close);
        await cancel.loadPreview();
        var done = 0;
        await tester.pumpMt(
          CancelFeeScreen(onDone: () => done++),
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider<CancellationCubit>.value(value: cancel),
          ],
        );
        await tester.tap(find.text('Continuar'));
        await tester.pump();
        await tester.ensureVisible(find.text('No uso los servicios'));
        await tester.pump();
        await tester.tap(find.text('No uso los servicios'));
        await tester.pump();
        await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar cuota'));
        await tester.pumpAndSettle();
        expect(kit.repo.lastCancelReason, CancelReason.notUsing);
        expect(find.text('Reactivar la renovación'), findsOneWidget);
        expect(find.text('Renovación cancelada'), findsOneWidget);
        expect(
          (await kit.repo.getMembership()).tryGetSuccess()!.autoRenew,
          isFalse,
        );

        await tester.tap(find.text('Reactivar la renovación'));
        await tester.pumpAndSettle();
        expect(done, 1);
        expect(
          (await kit.repo.getMembership()).tryGetSuccess()!.autoRenew,
          isTrue,
        );
      },
    );

    testWidgets('no reason is fine', (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.repo.cancel();
      expect(kit.repo.lastCancelReason, isNull);
    });

    testWidgets('a cancelled seat can be kept from the done screen', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final seat = kit.seat();
      addTearDown(seat.close);
      await seat.load();
      var done = 0;
      await tester.pumpMt(
        SeatCancelScreen(onDone: () => done++, clock: testClock),
        providers: [BlocProvider<ClaudeSeatCubit>.value(value: seat)],
      );
      await tester.tap(find.text('Seguir con la cancelación'));
      await tester.pump();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar plaza'));
      await tester.pumpAndSettle();
      expect(find.text('Plaza cancelada'), findsOneWidget);
      expect(find.text('Reactivar la plaza'), findsOneWidget);
      await tester.tap(find.text('Reactivar la plaza'));
      await tester.pumpAndSettle();
      expect(done, 1);
      expect(seat.state.seat!.state, ClaudeSeatState.active);
    });
  });
}
