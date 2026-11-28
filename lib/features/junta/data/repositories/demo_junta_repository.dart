import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class DemoJuntaRepository implements JuntaRepository {
  const DemoJuntaRepository();

  @override
  Future<Result<JuntaSummary, Failure>> getSummary() async => const Success(
    JuntaSummary(
      membersCount: 268,
      pendingApprovals: 2,
      renewalsDue: 14,
      seatsUsed: 16,
      seatsTotal: 20,
    ),
  );
}
