import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';

import '../../../../helpers/demo_subscriptions.dart';
import '../../../../helpers/failing_repository.dart';

class _MockPreview extends Mock implements PreviewCancellationUseCase {}

class _MockCancel extends Mock implements CancelMembershipUseCase {}

void main() {
  late _MockPreview preview;
  late _MockCancel cancel;

  setUp(() {
    preview = _MockPreview();
    cancel = _MockCancel();
    when(
      () => cancel(reason: any(named: 'reason')),
    ).thenAnswer((_) async => const Success<Uri?, Failure>(null));
  });

  CancellationCubit build() => CancellationCubit(preview, cancel);

  group('setReason', () {
    blocTest<CancellationCubit, CancellationState>(
      'keeps the chosen reason in the state',
      build: build,
      act: (c) => c.setReason(CancelReason.notUsing),
      expect: () => [const CancellationState(reason: CancelReason.notUsing)],
    );

    blocTest<CancellationCubit, CancellationState>(
      'clears the reason with null',
      build: build,
      seed: () => const CancellationState(reason: CancelReason.other),
      act: (c) => c.setReason(null),
      expect: () => [const CancellationState()],
    );

    blocTest<CancellationCubit, CancellationState>(
      'confirm sends the reason held in the state',
      build: build,
      seed: () => CancellationState(
        phase: CancellationPhase.ready,
        preview: CancellationPreview(
          accessUntil: DateTime.utc(2026, 9, 30),
          kept: const [],
          lost: const [],
        ),
      ),
      act: (c) async {
        c.setReason(CancelReason.finishedStudies);
        await c.confirm();
      },
      skip: 1,
      verify: (_) =>
          verify(() => cancel(reason: CancelReason.finishedStudies)).called(1),
    );
  });

  group('CancellationCubit', () {
    final now = DateTime(2026, 11, 28, 10);
    late DemoScenarioStore store;
    late DemoSubscriptionsRepo repo;

    setUp(() {
      store = DemoScenarioStore();
      repo = DemoSubscriptionsRepo(store, () => now);
    });

    tearDown(() => repo.dispose());

    blocTest<CancellationCubit, CancellationState>(
      'preview then confirm is done when no page is needed',
      build: () => CancellationCubit(
        PreviewCancellationUseCase(repo),
        CancelMembershipUseCase(repo),
      ),
      act: (c) async {
        await c.loadPreview();
        await c.confirm();
      },
      expect: () => [
        isA<CancellationState>().having(
          (s) => s.phase,
          'p',
          CancellationPhase.loadingPreview,
        ),
        isA<CancellationState>()
            .having((s) => s.phase, 'p', CancellationPhase.ready)
            .having(
              (s) => s.preview?.accessUntil,
              'until',
              DateTime.utc(2027, 5, 12),
            ),
        isA<CancellationState>().having(
          (s) => s.phase,
          'p',
          CancellationPhase.cancelling,
        ),
        isA<CancellationState>().having(
          (s) => s.phase,
          'p',
          CancellationPhase.done,
        ),
      ],
      verify: (_) async {
        final m = (await repo.getMembership()).tryGetSuccess()!;
        expect(m.state, MembershipState.noAutoRenew);
      },
    );

    blocTest<CancellationCubit, CancellationState>(
      'confirm without a preview does nothing',
      build: () => CancellationCubit(
        PreviewCancellationUseCase(repo),
        CancelMembershipUseCase(repo),
      ),
      act: (c) => c.confirm(),
      expect: () => <CancellationState>[],
    );

    blocTest<CancellationCubit, CancellationState>(
      'redirects when the repository answers with a portal page',
      build: () {
        final r = FailingRepository(inner: repo)
          ..cancelUri = Uri.parse('https://portal.example.invalid');
        return CancellationCubit(
          PreviewCancellationUseCase(r),
          CancelMembershipUseCase(r),
        );
      },
      act: (c) async {
        await c.loadPreview();
        await c.confirm();
      },
      skip: 3,
      expect: () => [
        isA<CancellationState>()
            .having((s) => s.phase, 'p', CancellationPhase.redirect)
            .having((s) => s.portalUrl?.host, 'host', 'portal.example.invalid'),
      ],
    );
  });
}
