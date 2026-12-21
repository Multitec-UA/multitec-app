import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

import '../../../../helpers/demo_subscriptions.dart';
import '../../../../helpers/failing_repository.dart';

class _Profile extends Mock implements GetProfileUseCase {}

class _Membership extends Mock implements GetMembershipUseCase {}

class _Claude extends Mock implements GetClaudeAccountsUseCase {}

void main() {
  final now = DateTime(2026, 11, 28, 10);
  late DemoScenarioStore store;
  late DemoSubscriptionsRepo repo;

  setUp(() {
    store = DemoScenarioStore();
    repo = DemoSubscriptionsRepo(store, () => now);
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

  test('a load that ends after a newer one is dropped '
      '(a refresh while the first load runs)', () async {
    final profile = (await repo.getProfile()).tryGetSuccess()!;
    final membership = (await repo.getMembership()).tryGetSuccess()!;
    final claude = (await repo.getClaudeAccounts()).tryGetSuccess()!;
    final getProfile = _Profile();
    final getMembership = _Membership();
    final getClaude = _Claude();
    final answers = <Completer<Result<MemberProfile, Failure>>>[];
    when(getProfile.call).thenAnswer((_) {
      final c = Completer<Result<MemberProfile, Failure>>();
      answers.add(c);
      return c.future;
    });
    when(getMembership.call).thenAnswer((_) async => Success(membership));
    when(getClaude.call).thenAnswer((_) async => Success(claude));
    final cubit = SubscriptionsCubit(
      getProfile: getProfile,
      getMembership: getMembership,
      getClaudeAccounts: getClaude,
      clock: () => now,
    );

    final first = cubit.load();
    final second = cubit.refresh();
    answers[1].complete(Success(profile));
    await second;
    answers[0].complete(const Error(NetworkFailure()));
    await first;

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.profile, profile);
    expect(cubit.state.failure, isNull);
    await cubit.close();
  });
}
