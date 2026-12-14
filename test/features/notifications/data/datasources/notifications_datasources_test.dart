import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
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
    final events = EventsMockDataSource(clock);
    final notes = AnnouncementsMockDataSource(clock);
    final list = await NotificationsMockDataSource(
      clock,
      events: () async => [
        for (final e in await events.getEvents()) e.toDomain(),
      ],
      announcements: () async => [
        for (final a in await notes.getAnnouncements()) a.toDomain(),
      ],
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

  test('mock: built from the supplied events and notices', () async {
    DateTime clock() => DateTime(2026, 11, 28, 10);
    var asked = 0;
    final source = NotificationsMockDataSource(
      clock,
      events: () async {
        asked++;
        return [
          MtEvent(
            id: 'e1',
            title: 'Charla',
            startsAt: DateTime(2026, 12, 2, 18, 30),
            category: EventCategory.values.first,
            location: 'Aula 1',
            attending: true,
          ),
          MtEvent(
            id: 'e2',
            title: 'Sin apuntarse',
            startsAt: DateTime(2026, 12, 3),
            category: EventCategory.values.first,
          ),
          MtEvent(
            id: 'e3',
            title: 'Pasado',
            startsAt: DateTime(2026, 11, 2),
            category: EventCategory.values.first,
            attending: true,
          ),
        ];
      },
      announcements: () async => [
        Announcement(
          id: 'a0',
          title: 'Solo junta',
          summary: 'x',
          publishedAt: DateTime(2026, 11, 27),
          boardOnly: true,
        ),
        Announcement(
          id: 'a1',
          title: 'Asamblea',
          summary: 'El jueves.',
          publishedAt: DateTime(2026, 11, 26),
        ),
        Announcement(
          id: 'a2',
          title: 'Otro',
          summary: 'y',
          publishedAt: DateTime(2026, 11, 25),
        ),
      ],
    );

    final list = await source.getNotifications();
    expect(list.map((n) => n.id), [
      'n-charge',
      'n-e1',
      'n-a1',
      'n-payment',
      'n-application',
    ]);
    expect(list[1].title, 'Charla, 2 dic a las 18:30');
    expect(list[1].detail, 'Aula 1. Estás apuntado.');
    expect(list[2].title, 'Asamblea');
    expect(list[2].detail, 'Aviso de la junta. El jueves.');
    expect(list[2].at, DateTime(2026, 11, 26));

    // Built once per session.
    await source.getNotifications();
    expect(asked, 1);
  });
}
