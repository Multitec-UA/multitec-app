import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class AllowMinecraftIpUseCase {
  const AllowMinecraftIpUseCase(this._repository);

  final ServicesRepository _repository;

  /// Allows the address the server sees for this member (365 days); returns
  /// the server as saved.
  Future<Result<ServiceStatus, Failure>> call({String? label}) =>
      _repository.allowMyIp(label: label);
}
