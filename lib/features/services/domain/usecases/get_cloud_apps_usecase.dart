import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class GetCloudAppsUseCase {
  const GetCloudAppsUseCase(this._repository);

  final ServicesRepository _repository;

  /// The apps this member deployed with Autodespliegue.
  Future<Result<List<CloudApp>, Failure>> call() => _repository.getCloudApps();
}
