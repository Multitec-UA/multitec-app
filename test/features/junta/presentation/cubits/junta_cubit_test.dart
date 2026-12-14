import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_state.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';

class _Summary extends Mock implements GetJuntaSummaryUseCase {}

class _Approvals extends Mock implements GetPendingApprovalsUseCase {}

class _Health extends Mock implements GetServiceHealthUseCase {}

class _Links extends Mock implements GetLinksUseCase {}

class _Decide extends Mock implements DecideApprovalUseCase {}

void main() {
  late _Summary summary;
  late _Approvals approvals;
  late _Health health;
  late _Links links;
  late _Decide decide;
  final now = DateTime(2026, 11, 28, 10);
  const failure = NetworkFailure();
  const aggregates = JuntaSummary(
    membersCount: 40,
    pendingApprovals: 1,
    renewalsDue: 2,
    seatsUsed: 3,
    seatsTotal: 5,
  );
  const approval = PendingApproval(
    id: 'a1',
    firstName: 'Ana',
    paidHoursAgo: 4,
    hoursLeft: 44,
  );
  const minecraft = ServiceHealth(name: 'Minecraft', ok: true);
  final minutes = QuickLink(
    id: 'l2',
    title: 'Actas',
    url: Uri.parse('https://drive.google.com/x'),
    category: QuickLinkCategory.board,
  );
  final loaded = JuntaState(
    status: RequestStatus.success,
    summary: aggregates,
    approvals: const [approval],
    health: const [minecraft],
    links: [minutes],
    lastUpdated: now,
  );

  void answerAll() {
    when(() => summary()).thenAnswer((_) async => const Success(aggregates));
    when(() => approvals()).thenAnswer((_) async => const Success([approval]));
    when(() => health()).thenAnswer((_) async => const Success([minecraft]));
    when(
      () => links(category: QuickLinkCategory.board),
    ).thenAnswer((_) async => Success([minutes]));
  }

  setUp(() {
    summary = _Summary();
    approvals = _Approvals();
    health = _Health();
    links = _Links();
    decide = _Decide();
  });

  JuntaCubit build() => JuntaCubit(
    getSummary: summary,
    getApprovals: approvals,
    getHealth: health,
    getLinks: links,
    decide: decide,
    clock: () => now,
  );

  test('starts with nothing loaded', () {
    final cubit = build();
    expect(cubit.state, const JuntaState());
    expect(cubit.state.hasData, isFalse);
    expect(cubit.state.isError, isFalse);
    cubit.close();
  });

  test('error only while there is no summary', () {
    expect(const JuntaState(status: RequestStatus.failure).isError, isTrue);
    expect(loaded.copyWith(status: RequestStatus.failure).isError, isFalse);
  });

  blocTest<JuntaCubit, JuntaState>(
    'load: loading, then every part and the board links only',
    setUp: answerAll,
    build: build,
    act: (c) => c.load(),
    expect: () => [const JuntaState(status: RequestStatus.loading), loaded],
    verify: (_) =>
        verify(() => links(category: QuickLinkCategory.board)).called(1),
  );

  blocTest<JuntaCubit, JuntaState>(
    'load keeps the parts that arrived and reports the first failure',
    setUp: () {
      answerAll();
      when(() => health()).thenAnswer((_) async => const Error(failure));
    },
    build: build,
    act: (c) => c.load(),
    expect: () => [
      const JuntaState(status: RequestStatus.loading),
      JuntaState(
        status: RequestStatus.failure,
        summary: aggregates,
        approvals: const [approval],
        links: [minutes],
        failure: failure,
      ),
    ],
  );

  blocTest<JuntaCubit, JuntaState>(
    'decide sends the decision, then reloads',
    setUp: () {
      answerAll();
      when(
        () => decide('a1', approve: true),
      ).thenAnswer((_) async => const Success(unit));
    },
    build: build,
    seed: () => loaded.copyWith(lastUpdated: DateTime(2026, 11, 27)),
    act: (c) => c.decide('a1', approve: true),
    expect: () => [
      loaded.copyWith(
        status: RequestStatus.loading,
        lastUpdated: DateTime(2026, 11, 27),
      ),
      loaded,
    ],
    verify: (_) => verify(() => decide('a1', approve: true)).called(1),
  );

  blocTest<JuntaCubit, JuntaState>(
    'decide failure keeps the data and does not reload',
    setUp: () => when(
      () => decide('a1', approve: false),
    ).thenAnswer((_) async => const Error(failure)),
    build: build,
    seed: () => loaded,
    act: (c) => c.decide('a1', approve: false),
    expect: () => [loaded.copyWith(failure: failure)],
    verify: (_) => verifyNever(() => summary()),
  );

  test('a load that ends after a newer one is dropped '
      '(a reload after a language switch)', () async {
    answerAll();
    final answers = <Completer<Result<JuntaSummary, Failure>>>[];
    when(() => summary()).thenAnswer((_) {
      final c = Completer<Result<JuntaSummary, Failure>>();
      answers.add(c);
      return c.future;
    });
    final cubit = build();

    final first = cubit.load();
    final second = cubit.load();
    answers[1].complete(const Success(aggregates));
    await second;
    answers[0].complete(const Error(failure));
    await first;

    expect(cubit.state, loaded);
    await cubit.close();
  });
}
