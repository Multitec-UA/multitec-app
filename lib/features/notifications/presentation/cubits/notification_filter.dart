import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';

/// The chips of the Avisos inbox: each one groups some notice kinds.
enum NotificationFilter {
  all,
  charges,
  events,
  board;

  bool includes(NotificationKind kind) => switch (this) {
    NotificationFilter.all => true,
    NotificationFilter.charges =>
      kind == NotificationKind.charge || kind == NotificationKind.payment,
    NotificationFilter.events => kind == NotificationKind.event,
    NotificationFilter.board =>
      kind == NotificationKind.board || kind == NotificationKind.application,
  };
}
