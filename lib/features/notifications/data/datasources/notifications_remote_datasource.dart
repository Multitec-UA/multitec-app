import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/notifications/data/dtos/notification_dto.dart';

/// `GET /v1/notifications`: built by the server from the member's own fee
/// and the agenda.
class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._api);

  final NetworkService _api;

  Future<List<NotificationDto>> getNotifications() async => [
    for (final n in await _api.getList('/v1/notifications', 'notifications'))
      NotificationDto.fromJson(n),
  ];
}
