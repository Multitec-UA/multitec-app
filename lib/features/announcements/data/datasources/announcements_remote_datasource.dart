import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/announcements/data/dtos/announcement_dto.dart';

/// `GET /v1/announcements`.
class AnnouncementsRemoteDataSource {
  AnnouncementsRemoteDataSource(this._api);

  final NetworkService _api;

  Future<List<AnnouncementDto>> getAnnouncements() async => [
    for (final a in await _api.getList('/v1/announcements', 'announcements'))
      AnnouncementDto.fromJson(a),
  ];
}
