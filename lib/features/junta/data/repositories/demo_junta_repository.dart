import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class DemoJuntaRepository implements JuntaRepository {
  DemoJuntaRepository();

  final List<PendingApproval> _pending = [
    const PendingApproval(
      id: 'ap-1',
      firstName: 'Marcos',
      paidHoursAgo: 6,
      hoursLeft: 42,
    ),
    const PendingApproval(
      id: 'ap-2',
      firstName: 'Irene',
      paidHoursAgo: 20,
      hoursLeft: 28,
    ),
    const PendingApproval(
      id: 'ap-3',
      firstName: 'Pablo',
      paidHoursAgo: 28,
      hoursLeft: 20,
    ),
  ];

  @override
  Future<Result<JuntaSummary, Failure>> getSummary() async => Success(
    JuntaSummary(
      membersCount: 268,
      pendingApprovals: _pending.length,
      renewalsDue: 14,
      seatsUsed: 127,
      seatsTotal: 150,
    ),
  );

  @override
  Future<Result<List<PendingApproval>, Failure>> getPendingApprovals() async =>
      Success(List.unmodifiable(_pending));

  @override
  Future<Result<List<ServiceHealth>, Failure>> getServiceHealth() async =>
      const Success([
        ServiceHealth(name: 'Minecraft', ok: true),
        ServiceHealth(name: 'Biblioteca', ok: true),
        ServiceHealth(name: 'Copias de seguridad', ok: true),
      ]);

  @override
  Future<Result<Unit, Failure>> decide(
    String id, {
    required bool approve,
  }) async {
    _pending.removeWhere((p) => p.id == id);
    return const Success(unit);
  }
}
