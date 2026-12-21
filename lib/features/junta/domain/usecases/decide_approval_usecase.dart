import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class DecideApprovalUseCase {
  const DecideApprovalUseCase(this._repository);

  final JuntaRepository _repository;

  /// Approves or rejects the application [id].
  Future<Result<Unit, Failure>> call(String id, {required bool approve}) =>
      _repository.decide(id, approve: approve);
}
