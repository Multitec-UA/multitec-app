import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

abstract class ServicesRepository {
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus();
  Future<Result<List<CloudApp>, Failure>> getCloudApps();
}
