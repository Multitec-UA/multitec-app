import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

/// `GET /v1/links`. Favourites live on the device (the cubit stores them).
class HttpLinksRepository implements LinksRepository {
  HttpLinksRepository(this._api);

  final NetworkService _api;
  List<QuickLink> _links = const [];

  @override
  Future<Result<List<QuickLink>, Failure>> getLinks() => guardAsync(() async {
    return _links = [
      for (final l in await _api.getList('/v1/links', 'links'))
        QuickLink(
          id: l['id'] as String,
          title: l['title'] as String,
          url: Uri.parse(l['url'] as String),
          description: l['description'] as String?,
          category:
              QuickLinkCategory.values
                  .where((c) => c.name == l['category'])
                  .firstOrNull ??
              QuickLinkCategory.tools,
        ),
    ];
  }, hint: 'HttpLinksRepository.getLinks');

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
