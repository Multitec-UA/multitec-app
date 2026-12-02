import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_state.dart';

class _Portal extends Mock implements OpenBillingPortalUseCase {}

class _Join extends Mock implements GetJoinUrlUseCase {}

void main() {
  late _Portal portal;
  late _Join join;
  final page = Uri.parse('https://billing.stripe.com/p/session/x');
  const failure = NetworkFailure();

  setUp(() {
    portal = _Portal();
    join = _Join();
  });

  MembershipActionsCubit build() =>
      MembershipActionsCubit(billingPortal: portal, joinUrl: join);

  test('starts idle', () {
    final cubit = build();
    expect(cubit.state.status, RequestStatus.initial);
    expect(cubit.state.redirect, isNull);
    cubit.close();
  });

  blocTest<MembershipActionsCubit, MembershipActionsState>(
    'billing portal: loading, then the page to open',
    setUp: () => when(() => portal()).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) => c.openBillingPortal(),
    expect: () => [
      const MembershipActionsState(
        status: RequestStatus.loading,
        action: MembershipAction.billingPortal,
      ),
      MembershipActionsState(
        status: RequestStatus.success,
        action: MembershipAction.billingPortal,
        redirect: page,
      ),
    ],
  );

  blocTest<MembershipActionsCubit, MembershipActionsState>(
    'a second action while one runs is ignored',
    setUp: () {
      when(() => portal()).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Success(page);
      });
      when(() => join()).thenAnswer((_) async => Success(page));
    },
    build: build,
    act: (c) async {
      final first = c.openBillingPortal();
      await c.join();
      await first;
    },
    expect: () => [
      const MembershipActionsState(
        status: RequestStatus.loading,
        action: MembershipAction.billingPortal,
      ),
      MembershipActionsState(
        status: RequestStatus.success,
        action: MembershipAction.billingPortal,
        redirect: page,
      ),
    ],
    verify: (_) => verifyNever(() => join()),
  );

  blocTest<MembershipActionsCubit, MembershipActionsState>(
    'billing portal: a failure carries the reason',
    setUp: () =>
        when(() => portal()).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.openBillingPortal(),
    skip: 1,
    expect: () => const [
      MembershipActionsState(
        status: RequestStatus.failure,
        action: MembershipAction.billingPortal,
        failure: failure,
      ),
    ],
  );

  blocTest<MembershipActionsCubit, MembershipActionsState>(
    'join: loading, then the checkout page',
    setUp: () => when(() => join()).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) => c.join(),
    expect: () => [
      const MembershipActionsState(
        status: RequestStatus.loading,
        action: MembershipAction.join,
      ),
      MembershipActionsState(
        status: RequestStatus.success,
        action: MembershipAction.join,
        redirect: page,
      ),
    ],
  );

  blocTest<MembershipActionsCubit, MembershipActionsState>(
    'join: a failure carries the reason',
    setUp: () =>
        when(() => join()).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.join(),
    skip: 1,
    expect: () => const [
      MembershipActionsState(
        status: RequestStatus.failure,
        action: MembershipAction.join,
        failure: failure,
      ),
    ],
  );
}
