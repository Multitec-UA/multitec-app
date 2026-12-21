import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_state.dart';

class _Add extends Mock implements AddClaudeAccountUseCase {}

class _Cancel extends Mock implements CancelClaudeAccountUseCase {}

class _Resume extends Mock implements ResumeClaudeAccountUseCase {}

class _Portal extends Mock implements OpenClaudeAccountPortalUseCase {}

class _Waitlist extends Mock implements JoinClaudeWaitlistUseCase {}

void main() {
  late _Add add;
  late _Cancel cancel;
  late _Resume resume;
  late _Portal portal;
  late _Waitlist waitlist;
  final page = Uri.parse('https://billing.stripe.com/p/session/x');
  const failure = NetworkFailure();

  setUpAll(() => registerFallbackValue(ClaudeTier.standard));

  setUp(() {
    add = _Add();
    cancel = _Cancel();
    resume = _Resume();
    portal = _Portal();
    waitlist = _Waitlist();
  });

  ClaudeAccountsCubit build() => ClaudeAccountsCubit(
    add: add,
    cancel: cancel,
    resume: resume,
    portal: portal,
    waitlist: waitlist,
  );

  const busy = ClaudeAccountsState(
    status: RequestStatus.loading,
    action: ClaudeAccountAction.portal,
    accountId: 'sub_A1',
  );

  test('starts idle with nothing busy', () {
    final cubit = build();
    expect(cubit.state.status, RequestStatus.initial);
    expect(cubit.state.busyId, isNull);
    cubit.close();
  });

  test('the account is busy only while its action runs', () {
    expect(busy.busyId, 'sub_A1');
    expect(busy.copyWith(status: RequestStatus.success).busyId, isNull);
  });

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'portal: busy on that account, then the page to open',
    setUp: () =>
        when(() => portal('sub_A1')).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) => c.openPortal('sub_A1'),
    expect: () => [
      busy,
      busy.copyWith(status: RequestStatus.success, redirect: page),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'portal: a failure carries the reason',
    setUp: () => when(
      () => portal('sub_A1'),
    ).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.openPortal('sub_A1'),
    expect: () => [
      busy,
      busy.copyWith(status: RequestStatus.failure, failure: failure),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'the same portal twice emits both results (one-shot effects)',
    setUp: () =>
        when(() => portal('sub_A1')).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) async {
      await c.openPortal('sub_A1');
      await c.openPortal('sub_A1');
    },
    expect: () => [
      busy,
      busy.copyWith(status: RequestStatus.success, redirect: page),
      busy,
      busy.copyWith(status: RequestStatus.success, redirect: page),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'a second action while one runs is ignored, so no result is credited '
    'to the wrong action',
    setUp: () {
      when(() => portal('sub_A1')).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Success(page);
      });
      when(() => cancel('sub_B2')).thenAnswer((_) async => const Success(null));
    },
    build: build,
    act: (c) async {
      final first = c.openPortal('sub_A1');
      await c.cancel('sub_B2');
      await first;
    },
    expect: () => [
      busy,
      busy.copyWith(status: RequestStatus.success, redirect: page),
    ],
    verify: (_) => verifyNever(() => cancel(any())),
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'cancel done in the app: success with no page',
    setUp: () => when(
      () => cancel('sub_B2'),
    ).thenAnswer((_) async => const Success(null)),
    build: build,
    act: (c) => c.cancel('sub_B2'),
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.loading,
        action: ClaudeAccountAction.cancel,
        accountId: 'sub_B2',
      ),
      ClaudeAccountsState(
        status: RequestStatus.success,
        action: ClaudeAccountAction.cancel,
        accountId: 'sub_B2',
      ),
    ],
    verify: (_) => verify(() => cancel('sub_B2')).called(1),
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'cancel finished in Stripe: success with the page',
    setUp: () =>
        when(() => cancel('sub_B2')).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) => c.cancel('sub_B2'),
    skip: 1,
    expect: () => [
      ClaudeAccountsState(
        status: RequestStatus.success,
        action: ClaudeAccountAction.cancel,
        accountId: 'sub_B2',
        redirect: page,
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'resume: busy on that account, then success',
    setUp: () => when(
      () => resume('sub_B2'),
    ).thenAnswer((_) async => const Success(null)),
    build: build,
    act: (c) => c.resume('sub_B2'),
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.loading,
        action: ClaudeAccountAction.resume,
        accountId: 'sub_B2',
      ),
      ClaudeAccountsState(
        status: RequestStatus.success,
        action: ClaudeAccountAction.resume,
        accountId: 'sub_B2',
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'resume: a failure carries the reason',
    setUp: () => when(
      () => resume('sub_B2'),
    ).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.resume('sub_B2'),
    skip: 1,
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.failure,
        action: ClaudeAccountAction.resume,
        accountId: 'sub_B2',
        failure: failure,
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'add: loading, then the checkout page',
    setUp: () => when(
      () => add(ClaudeTier.premium),
    ).thenAnswer((_) async => Success(page)),
    build: build,
    act: (c) => c.add(ClaudeTier.premium),
    expect: () => [
      const ClaudeAccountsState(
        status: RequestStatus.loading,
        action: ClaudeAccountAction.add,
      ),
      ClaudeAccountsState(
        status: RequestStatus.success,
        action: ClaudeAccountAction.add,
        redirect: page,
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'add: a failure carries the reason',
    setUp: () =>
        when(() => add(any())).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.add(ClaudeTier.standard),
    skip: 1,
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.failure,
        action: ClaudeAccountAction.add,
        failure: failure,
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'waitlist: loading, then success',
    setUp: () =>
        when(() => waitlist()).thenAnswer((_) async => const Success(unit)),
    build: build,
    act: (c) => c.joinWaitlist(),
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.loading,
        action: ClaudeAccountAction.waitlist,
      ),
      ClaudeAccountsState(
        status: RequestStatus.success,
        action: ClaudeAccountAction.waitlist,
      ),
    ],
  );

  blocTest<ClaudeAccountsCubit, ClaudeAccountsState>(
    'waitlist: a failure carries the reason',
    setUp: () =>
        when(() => waitlist()).thenAnswer((_) async => const Error(failure)),
    build: build,
    act: (c) => c.joinWaitlist(),
    skip: 1,
    expect: () => const [
      ClaudeAccountsState(
        status: RequestStatus.failure,
        action: ClaudeAccountAction.waitlist,
        failure: failure,
      ),
    ],
  );
}
