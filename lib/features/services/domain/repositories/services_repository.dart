import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

abstract class ServicesRepository {
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus();
  Future<Result<List<CloudApp>, Failure>> getCloudApps();

  Future<Result<ServiceHighlights, Failure>> getHighlights();

  /// Allows the address the server sees for this member (365 days).
  Future<Result<ServiceStatus, Failure>> allowMyIp({String? label});

  Future<Result<ServiceStatus, Failure>> removeAllowedIp(String id);
}
