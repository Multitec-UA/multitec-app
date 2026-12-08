import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';

class _Repo extends Mock implements JuntaRepository {}

void main() {
  late _Repo repo;
  const failure = NetworkFailure();
  const summary = JuntaSummary(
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
  const health = ServiceHealth(name: 'Minecraft', ok: true);

  setUp(() => repo = _Repo());

  group('GetJuntaSummaryUseCase', () {
    test('returns the aggregates from the repository', () async {
      when(repo.getSummary).thenAnswer((_) async => const Success(summary));
      final r = await GetJuntaSummaryUseCase(repo)();
      expect(r.tryGetSuccess(), summary);
    });

    test('passes a failure through', () async {
      when(repo.getSummary).thenAnswer((_) async => const Error(failure));
      final r = await GetJuntaSummaryUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('GetPendingApprovalsUseCase', () {
    test('returns the applications waiting for the board', () async {
      when(
        repo.getPendingApprovals,
      ).thenAnswer((_) async => const Success([approval]));
      final r = await GetPendingApprovalsUseCase(repo)();
      expect(r.tryGetSuccess(), [approval]);
    });

    test('passes a failure through', () async {
      when(
        repo.getPendingApprovals,
      ).thenAnswer((_) async => const Error(failure));
      final r = await GetPendingApprovalsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('GetServiceHealthUseCase', () {
    test('returns the house services', () async {
      when(
        repo.getServiceHealth,
      ).thenAnswer((_) async => const Success([health]));
      final r = await GetServiceHealthUseCase(repo)();
      expect(r.tryGetSuccess(), [health]);
    });

    test('passes a failure through', () async {
      when(repo.getServiceHealth).thenAnswer((_) async => const Error(failure));
      final r = await GetServiceHealthUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('DecideApprovalUseCase', () {
    test('sends the decision on that application', () async {
      when(
        () => repo.decide('a1', approve: true),
      ).thenAnswer((_) async => const Success(unit));
      final r = await DecideApprovalUseCase(repo)('a1', approve: true);
      expect(r.isSuccess(), isTrue);
      verify(() => repo.decide('a1', approve: true)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.decide('a1', approve: false),
      ).thenAnswer((_) async => const Error(failure));
      final r = await DecideApprovalUseCase(repo)('a1', approve: false);
      expect(r.tryGetError(), failure);
    });
  });
}
