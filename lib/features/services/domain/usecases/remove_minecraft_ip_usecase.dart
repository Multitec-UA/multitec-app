import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class RemoveMinecraftIpUseCase {
  const RemoveMinecraftIpUseCase(this._repository);

  final ServicesRepository _repository;

  /// Takes the allowed address [id] off; returns the server as saved.
  Future<Result<ServiceStatus, Failure>> call(String id) =>
      _repository.removeAllowedIp(id);
}
