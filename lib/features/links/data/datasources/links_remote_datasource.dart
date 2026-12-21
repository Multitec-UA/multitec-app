import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/links/data/dtos/link_dto.dart';

/// `GET /v1/links`.
class LinksRemoteDataSource {
  LinksRemoteDataSource(this._api);

  final NetworkService _api;

  Future<List<LinkDto>> getLinks() async => [
    for (final l in await _api.getList('/v1/links', 'links'))
      LinkDto.fromJson(l),
  ];
}
