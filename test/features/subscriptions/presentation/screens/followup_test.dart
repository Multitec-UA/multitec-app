import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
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
  });
}
