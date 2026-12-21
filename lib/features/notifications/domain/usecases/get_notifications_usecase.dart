import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  const GetNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  /// Newest first.
  Future<Result<List<AppNotification>, Failure>> call() =>
      _repository.getNotifications();
}
