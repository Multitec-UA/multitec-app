import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

class LinksRepositoryImpl implements LinksRepository {
  LinksRepositoryImpl(this._dataSource);

  final LinksRemoteDataSource _dataSource;

  @override
  Future<Result<List<QuickLink>, Failure>> getLinks() => guardAsync(
    () async => [for (final l in await _dataSource.getLinks()) l.toDomain()],
    hint: 'LinksRepository.getLinks',
  );
}
