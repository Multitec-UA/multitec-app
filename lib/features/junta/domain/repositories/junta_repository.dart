import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';

abstract class JuntaRepository {
  Future<Result<JuntaSummary, Failure>> getSummary();

  Future<Result<List<PendingApproval>, Failure>> getPendingApprovals();

  Future<Result<List<ServiceHealth>, Failure>> getServiceHealth();

  /// `POST /v1/junta/approvals/{id}`.
  Future<Result<Unit, Failure>> decide(String id, {required bool approve});
}
