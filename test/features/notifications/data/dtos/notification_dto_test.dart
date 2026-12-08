import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/notifications/data/dtos/notification_dto.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';

void main() {
  test('toDomain reads every field', () {
    final n = NotificationDto.fromJson({
      'id': 'a',
      'kind': 'payment',
      'title': 'T',
      'detail': 'D',
      'at': '2026-11-01T00:00:00',
      'unread': true,
    }).toDomain();
    expect(n.id, 'a');
    expect(n.kind, NotificationKind.payment);
    expect(n.title, 'T');
    expect(n.detail, 'D');
    expect(n.at, DateTime(2026, 11));
    expect(n.unread, isTrue);
  });

  test('unknown kind is an event; missing text is empty; read', () {
    final n = NotificationDto.fromJson({
      'id': 'a',
      'kind': 'other',
      'at': '2026-11-01',
    }).toDomain();
    expect(n.kind, NotificationKind.event);
    expect(n.title, '');
    expect(n.detail, '');
    expect(n.unread, isFalse);
  });
}
