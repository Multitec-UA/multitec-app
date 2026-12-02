import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class GetServiceHighlightsUseCase {
  const GetServiceHighlightsUseCase(this._repository);

  final ServicesRepository _repository;

  /// Numbers on the Servicios cards that come from other systems.
  Future<Result<ServiceHighlights, Failure>> call() =>
      _repository.getHighlights();
}
