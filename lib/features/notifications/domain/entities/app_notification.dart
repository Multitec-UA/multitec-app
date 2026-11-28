enum NotificationKind { charge, event, board, payment, application }

/// One line of the Avisos inbox.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.at,
    this.unread = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String detail;
  final DateTime at;
  final bool unread;

  AppNotification read() =>
      AppNotification(id: id, kind: kind, title: title, detail: detail, at: at);
}
