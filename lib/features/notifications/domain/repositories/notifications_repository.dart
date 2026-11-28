import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';

abstract class NotificationsRepository {
  /// Newest first.
  Future<Result<List<AppNotification>, Failure>> getNotifications();

  /// `POST /v1/notifications/read`.
  Future<Result<Unit, Failure>> markAllRead();
}
