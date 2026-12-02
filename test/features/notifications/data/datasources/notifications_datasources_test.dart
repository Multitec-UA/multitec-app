import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  test('remote: GET /v1/notifications', () async {
    final api = apiWith({
      '/v1/notifications': {
        'notifications': [
          {'id': 'a', 'kind': 'charge', 'at': '2026-11-01T00:00:00'},
        ],
      },
    });
    final list = await NotificationsRemoteDataSource(api).getNotifications();
    expect(list.single.id, 'a');
    verify(() => api.get<dynamic>('/v1/notifications')).called(1);
  });

  test('mock: built from the demo events and notices, newest first', () async {
    DateTime clock() => DateTime(2026, 11, 28, 10);
    final list = await NotificationsMockDataSource(
      clock,
      EventsMockDataSource(clock),
      AnnouncementsMockDataSource(clock),
    ).getNotifications();
    expect(list.map((n) => n.id), [
      'n-charge',
      'n-ev-flutter',
      'n-an-1',
      'n-payment',
      'n-application',
    ]);
    expect(
      list[1].title,
      startsWith('Taller de Flutter para principiantes, 4 dic'),
    );
    expect(list[1].detail, 'EPS, aula 0.04. Estás apuntado.');
    expect(list[2].detail, startsWith('Aviso de la junta. '));
  });
}
