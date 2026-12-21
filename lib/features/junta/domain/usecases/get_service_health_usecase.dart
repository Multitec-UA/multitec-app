import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class GetServiceHealthUseCase {
  const GetServiceHealthUseCase(this._repository);

  final JuntaRepository _repository;

  /// State of the house services.
  Future<Result<List<ServiceHealth>, Failure>> call() =>
      _repository.getServiceHealth();
}
