import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class GetJuntaSummaryUseCase {
  const GetJuntaSummaryUseCase(this._repository);

  final JuntaRepository _repository;

  Future<Result<JuntaSummary, Failure>> call() => _repository.getSummary();
}
