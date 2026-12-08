import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class GetPendingApprovalsUseCase {
  const GetPendingApprovalsUseCase(this._repository);

  final JuntaRepository _repository;

  /// Applications waiting for the board.
  Future<Result<List<PendingApproval>, Failure>> call() =>
      _repository.getPendingApprovals();
}
