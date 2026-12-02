import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

/// Favourites live on the device (the cubit stores them); here they last
/// until the links are loaded again.
class LinksRepositoryImpl implements LinksRepository {
  LinksRepositoryImpl(this._dataSource);

  final LinksRemoteDataSource _dataSource;
  List<QuickLink> _links = const [];

  @override
  Future<Result<List<QuickLink>, Failure>> getLinks() => guardAsync(
    () async =>
        _links = [for (final l in await _dataSource.getLinks()) l.toDomain()],
    hint: 'LinksRepository.getLinks',
  );

  @override
  Future<Result<QuickLink, Failure>> setFavourite(
    String linkId, {
    required bool favourite,
  }) async {
    final i = _links.indexWhere((l) => l.id == linkId);
    if (i < 0) return const Error(AppFailure(code: 'link_not_found'));
    final updated = _links[i].copyWith(favourite: favourite);
    _links = [..._links]..[i] = updated;
    return Success(updated);
  }
}
