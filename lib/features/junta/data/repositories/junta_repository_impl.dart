import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

class JuntaRepositoryImpl implements JuntaRepository {
  JuntaRepositoryImpl(this._dataSource);

  final JuntaRemoteDataSource _dataSource;

  @override
  Future<Result<JuntaSummary, Failure>> getSummary() => guardAsync(
    () async => (await _dataSource.getSummary()).toDomain(),
    hint: 'JuntaRepository.getSummary',
  );

  @override
  Future<Result<List<PendingApproval>, Failure>> getPendingApprovals() =>
      guardAsync(
        () async => [
          for (final a in await _dataSource.getPendingApprovals()) a.toDomain(),
        ],
        hint: 'JuntaRepository.getPendingApprovals',
      );

  @override
  Future<Result<List<ServiceHealth>, Failure>> getServiceHealth() => guardAsync(
    () async => [
      for (final s in await _dataSource.getServiceHealth()) s.toDomain(),
    ],
    hint: 'JuntaRepository.getServiceHealth',
  );

  @override
  Future<Result<Unit, Failure>> decide(String id, {required bool approve}) =>
      guardRefusable(() async {
        await _dataSource.decide(id, approve: approve);
        return unit;
      }, hint: 'JuntaRepository.decide');
}
