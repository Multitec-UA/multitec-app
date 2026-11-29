import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';

/// `GET /v1/notifications`: built by the server from the member's own fee
/// and the agenda. Read state is kept in memory for this session.
class HttpNotificationsRepository implements NotificationsRepository {
  HttpNotificationsRepository(this._api);

  final NetworkService _api;
  bool _allRead = false;

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() =>
      guardAsync(() async {
        final items = [
          for (final n in await _api.getList(
            '/v1/notifications',
            'notifications',
          ))
            AppNotification(
              id: n['id'] as String,
              kind:
                  NotificationKind.values
                      .where((k) => k.name == n['kind'])
                      .firstOrNull ??
                  NotificationKind.event,
              title: n['title'] as String? ?? '',
              detail: n['detail'] as String? ?? '',
              at: DateTime.parse(n['at'] as String),
              unread: !_allRead && (n['unread'] as bool? ?? false),
            ),
        ]..sort((a, b) => b.at.compareTo(a.at));
        return items;
      }, hint: 'HttpNotificationsRepository.getNotifications');

  @override
  Future<Result<Unit, Failure>> markAllRead() async {
    _allRead = true;
    return const Success(unit);
  }
}
