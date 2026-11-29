import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/request_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

import '../data/failing_repository.dart';

void main() {
  final now = DateTime(2026, 11, 28, 10);
  late DemoScenarioStore store;
  late DemoSubscriptionsRepository repo;

  setUp(() {
    store = DemoScenarioStore();
    repo = DemoSubscriptionsRepository(store, () => now);
  });

  tearDown(() => repo.dispose());

  SubscriptionsCubit subscriptions(SubscriptionsRepository r) =>
      SubscriptionsCubit(
        getProfile: GetProfileUseCase(r),
        getMembership: GetMembershipUseCase(r),
        getClaudeAccounts: GetClaudeAccountsUseCase(r),
        clock: () => now,
      );

  group('SubscriptionsCubit', () {
    test('starts empty and loading is "first load"', () {
      final cubit = subscriptions(repo);
      expect(cubit.state.status, RequestStatus.initial);
      expect(cubit.state.hasData, isFalse);
      cubit.close();
    });

    blocTest<SubscriptionsCubit, SubscriptionsState>(
      'loads profile, membership and seat, and stamps lastUpdated',
      build: () => subscriptions(repo),
      act: (c) => c.load(),
      expect: () => [
        isA<SubscriptionsState>()
            .having((s) => s.status, 'status', RequestStatus.loading)
            .having((s) => s.isLoading, 'isLoading', isTrue),
        isA<SubscriptionsState>()
            .having((s) => s.status, 'status', RequestStatus.success)
            .having((s) => s.isReady, 'isReady', isTrue)
            .having((s) => s.lastUpdated, 'lastUpdated', now)
            .having((s) => s.membership?.state, 'state', MembershipState.active)
            .having((s) => s.claude?.count, 'claude accounts', 2)
            .having((s) => s.profile?.firstName, 'name', 'Lucía'),
      ],
    );

    blocTest<SubscriptionsCubit, SubscriptionsState>(
      'first load that fails is an error with no data',
      build: () => subscriptions(FailingRepository()),
      act: (c) => c.load(),
      expect: () => [
        isA<SubscriptionsState>().having((s) => s.isLoading, 'loading', isTrue),
        isA<SubscriptionsState>()
            .having((s) => s.isError, 'isError', isTrue)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>())
            .having((s) => s.hasData, 'hasData', isFalse),
      ],
    );

    test('a failed refresh keeps the last good data and its date', () async {
      final flaky = FailingRepository(inner: repo);
      final cubit = subscriptions(flaky);
      await cubit.load();
      final good = cubit.state;
      expect(good.isReady, isTrue);

      flaky.failing = true;
      final states = <SubscriptionsState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.first.isRefreshing, isTrue);
      expect(states.last.isStale, isTrue);
      expect(states.last.membership, good.membership);
      expect(states.last.claude, good.claude);
      expect(states.last.lastUpdated, good.lastUpdated);
      expect(states.last.failure, isA<NetworkFailure>());
      await cubit.close();
    });

    test('a partial failure updates what worked and flags the rest', () async {
      final flaky = FailingRepository(inner: repo)..failSeat = true;
      final cubit = subscriptions(flaky);
      await cubit.load();
      expect(cubit.state.status, RequestStatus.failure);
      expect(cubit.state.membership, isNotNull);
      expect(cubit.state.claude, isNull);
      expect(cubit.state.lastUpdated, isNull);
      await cubit.close();
    });

    test('does not emit after close', () async {
      final cubit = subscriptions(repo);
      final f = cubit.load();
      await cubit.close();
      await f; // must not throw
    });
  });

  group('RenewalCubit', () {
    RenewalCubit build() =>
        RenewalCubit(QuoteRenewalUseCase(repo), StartRenewalUseCase(repo));

    blocTest<RenewalCubit, RenewalState>(
      'quote then confirm ends in a redirect with the payment page',
      build: build,
      act: (c) async {
        await c.loadQuote();
        await c.confirm();
      },
      expect: () => [
        isA<RenewalState>().having(
          (s) => s.phase,
          'p',
          RenewalPhase.loadingQuote,
        ),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.ready)
            .having((s) => s.quote?.daysKept, 'kept', 165),
        isA<RenewalState>().having((s) => s.phase, 'p', RenewalPhase.starting),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.redirect)
            .having((s) => s.checkoutUrl, 'url', isNotNull),
      ],
    );

    blocTest<RenewalCubit, RenewalState>(
      'confirm before the quote is ready does nothing',
      build: build,
      act: (c) => c.confirm(),
      expect: () => <RenewalState>[],
    );

    blocTest<RenewalCubit, RenewalState>(
      'a failing quote ends in failure',
      build: () => RenewalCubit(
        QuoteRenewalUseCase(FailingRepository()),
        StartRenewalUseCase(FailingRepository()),
      ),
      act: (c) => c.loadQuote(),
      expect: () => [
        isA<RenewalState>().having(
          (s) => s.phase,
          'p',
          RenewalPhase.loadingQuote,
        ),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.failure)
            .having((s) => s.failure, 'f', isA<NetworkFailure>()),
      ],
    );
  });

  group('CancellationCubit', () {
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

  group('ClaudeSeatCubit', () {
    ClaudeSeatCubit build(SubscriptionsRepository r) => ClaudeSeatCubit(
      getSeat: GetClaudeSeatUseCase(r),
      requestSeat: RequestClaudeSeatUseCase(r),
      cancelSeat: CancelClaudeSeatUseCase(r),
    );

    blocTest<ClaudeSeatCubit, ClaudeSeatViewState>(
      'load shows the seat and adopts its tier',
      build: () => build(repo),
      act: (c) => c.load(),
      expect: () => [
        isA<ClaudeSeatViewState>().having(
          (s) => s.status,
          's',
          RequestStatus.loading,
        ),
        isA<ClaudeSeatViewState>()
            .having((s) => s.seat?.state, 'seat', ClaudeSeatState.active)
            .having((s) => s.selectedTier, 'tier', ClaudeTier.standard),
      ],
    );

    blocTest<ClaudeSeatCubit, ClaudeSeatViewState>(
      'request is ignored while the member already has a seat',
      build: () => build(repo),
      act: (c) async {
        await c.load();
        await c.request();
      },
      skip: 2,
      expect: () => <ClaudeSeatViewState>[],
    );

    blocTest<ClaudeSeatCubit, ClaudeSeatViewState>(
      'a visitor picks premium and gets the payment page',
      build: () {
        store.value = DemoScenario.notMember;
        return build(repo);
      },
      act: (c) async {
        await c.load();
        c.selectTier(ClaudeTier.premium);
        await c.request();
      },
      verify: (c) {
        expect(c.state.redirectUrl, isNotNull);
        expect(c.state.action, SeatAction.idle);
        expect(c.state.selectedTier, ClaudeTier.premium);
      },
    );

    blocTest<ClaudeSeatCubit, ClaudeSeatViewState>(
      'cancel reloads the seat when no page is needed',
      build: () => build(repo),
      act: (c) async {
        await c.load();
        await c.cancel();
      },
      verify: (c) {
        expect(c.state.seat?.state, ClaudeSeatState.cancelling);
        expect(c.state.action, SeatAction.idle);
        expect(c.state.redirectUrl, isNull);
      },
    );

    blocTest<ClaudeSeatCubit, ClaudeSeatViewState>(
      'a failing load is a failure',
      build: () => build(FailingRepository()),
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, RequestStatus.failure);
        expect(c.state.failure, isA<NetworkFailure>());
      },
    );
  });
}
