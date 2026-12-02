import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  ServicesRepositoryImpl(this._dataSource);

  final ServicesRemoteDataSource _dataSource;

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() => guardAsync(
    () async => (await _dataSource.getMinecraftStatus()).toDomain(),
    hint: 'ServicesRepository.getMinecraftStatus',
  );

  @override
  Future<Result<List<CloudApp>, Failure>> getCloudApps() => guardAsync(
    () async => [
      for (final a in await _dataSource.getCloudApps()) a.toDomain(),
    ],
    hint: 'ServicesRepository.getCloudApps',
  );

  @override
  Future<Result<ServiceHighlights, Failure>> getHighlights() => guardAsync(
    () async => (await _dataSource.getHighlights()).toDomain(),
    hint: 'ServicesRepository.getHighlights',
  );

  @override
  Future<Result<ServiceStatus, Failure>> allowMyIp({String? label}) =>
      guardRefusable(
        () async => (await _dataSource.allowMyIp(label: label)).toDomain(),
        hint: 'ServicesRepository.allowMyIp',
      );

  @override
  Future<Result<ServiceStatus, Failure>> removeAllowedIp(String id) =>
      guardRefusable(
        () async => (await _dataSource.removeAllowedIp(id)).toDomain(),
        hint: 'ServicesRepository.removeAllowedIp',
      );
}
