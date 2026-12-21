import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';

import '../../../../helpers/failing_repository.dart';
import '../../../../helpers/pump_mt.dart';

/// The server's answer to a visitor: `404 {"code": "not_member"}`.
class _VisitorPreview extends DemoSubscriptionsRepo {
  _VisitorPreview()
    : super(DemoScenarioStore(initial: DemoScenario.notMember), testClock);

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() async =>
      const Error(AppFailure(code: 'http_404:not_member'));
}

void main() {
  testWidgets('cancel step 1: Mantener is the filled button, no repeats', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final cancel = kit.cancellation();
    addTearDown(cancel.close);
    await cancel.loadPreview();
    await tester.pumpMt(
      CancelFeeScreen(onDone: () {}),
      providers: [
        BlocProvider.value(value: kit.subscriptions),
        BlocProvider<CancellationCubit>.value(value: cancel),
      ],
    );
    expect(
      find.widgetWithText(FilledButton, 'Mantener mi cuota'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Continuar'), findsOneWidget);
    expect(find.text('Acceso de socio'), findsNothing);
    await tester.scrollTo(find.textContaining('No hay devolución'));
    expect(find.textContaining('cuentas de Claude son aparte'), findsOneWidget);
  });
  group('Stripe redirect answers', () {
    testWidgets('fee cancel finished in Stripe says so on the done screen', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final repo = FailingRepository(inner: kit.repo)
        ..cancelUri = Uri.parse('https://billing.stripe.com/p/session/x');
      final cubit = CancellationCubit(
        PreviewCancellationUseCase(repo),
        CancelMembershipUseCase(repo),
        ResumeMembershipUseCase(repo),
      );
      addTearDown(cubit.close);
      await cubit.loadPreview();
      await tester.pumpMt(
        CancelFeeScreen(onDone: () {}, initialStep: 1),
        providers: [
          BlocProvider<CancellationCubit>.value(value: cubit),
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
        ],
      );
      await cubit.confirm();
      await tester.pumpAndSettle();
      expect(cubit.state.phase, CancellationPhase.redirect);
      expect(find.text('Termina en Stripe'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Abrir Stripe'), findsOneWidget);
      expect(
        find.textContaining('tu cuota se sigue renovando'),
        findsOneWidget,
      );
    });
  });

  // R2-functional 10: a visitor on /fee/cancel reads "No eres socio".
  testWidgets('cancel fee as a visitor says so, not "could not load"', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.notMember);
    addTearDown(kit.dispose);
    final repo = _VisitorPreview();
    addTearDown(repo.dispose);
    final cubit = CancellationCubit(
      PreviewCancellationUseCase(repo),
      CancelMembershipUseCase(repo),
    );
    addTearDown(cubit.close);
    await cubit.loadPreview();
    await tester.pumpMt(
      BlocProvider.value(
        value: cubit,
        child: CancelFeeScreen(onDone: () {}),
      ),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    expect(find.text('No eres socio'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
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

  testWidgets('cancelling the fee takes two steps and reaches the result', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final cancel = kit.cancellation();
    addTearDown(cancel.close);
    await cancel.loadPreview();
    await tester.pumpMt(
      CancelFeeScreen(onDone: () {}),
      providers: [
        subscriptionsProvider(kit),
        BlocProvider<CancellationCubit>.value(value: cancel),
      ],
    );
    expect(find.text('¿QUÉ PASA SI CANCELAS?'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('CONFIRMA LA CANCELACIÓN'), findsOneWidget);
    // Keep the fee is the filled button; cancel is the outlined one.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar cuota'));
    await tester.pumpAndSettle();
    expect(find.text('Renovación cancelada'), findsOneWidget);
    expect(find.text('Volver a Planes'), findsOneWidget);
  });
}
