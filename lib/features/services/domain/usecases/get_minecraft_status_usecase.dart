import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class GetMinecraftStatusUseCase {
  const GetMinecraftStatusUseCase(this._repository);

  final ServicesRepository _repository;

  /// The server and this member's access to it.
  Future<Result<ServiceStatus, Failure>> call() =>
      _repository.getMinecraftStatus();
}
