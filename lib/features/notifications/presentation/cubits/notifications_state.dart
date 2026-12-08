import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notification_filter.dart';

part 'notifications_state.freezed.dart';

@freezed
abstract class NotificationsState with _$NotificationsState {
  const factory NotificationsState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(<AppNotification>[]) List<AppNotification> items,
    @Default(NotificationFilter.all) NotificationFilter filter,
    DateTime? lastUpdated,
    Failure? failure,
  }) = _NotificationsState;

  const NotificationsState._();

  int get unread => items.where((n) => n.unread).length;

  List<AppNotification> get visible =>
      items.where((n) => filter.includes(n.kind)).toList();
}
