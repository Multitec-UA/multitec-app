import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  group('EventsRemoteDataSource', () {
    test('asks for tentative events on /v1/events', () async {
      final api = apiWith({
        EventsRemoteDataSource.eventsPath: {
          'events': [
            {'id': 'a', 'title': 'A', 'starts_at': '2026-12-10T18:00'},
            'not an object',
          ],
        },
      });
      final events = await EventsRemoteDataSource(api).getEvents();
      expect(EventsRemoteDataSource.eventsPath, '/v1/events?include=tentative');
      expect(events.single.id, 'a');
      verify(() => api.get<dynamic>('/v1/events?include=tentative')).called(1);
    });

    test('sign-up is refused without calling the server', () async {
      final api = MockNetworkService();
      await expectLater(
        EventsRemoteDataSource(api).setAttending('a', attending: true),
        throwsA(
          isA<ApiRefusal>().having((r) => r.code, 'code', 'not_available'),
        ),
      );
      verifyZeroInteractions(api);
    });
  });

  group('EventsMockDataSource', () {
    final now = DateTime(2026, 11, 28, 10);

    test('the demo agenda is sorted and relative to the clock', () async {
      final events = await EventsMockDataSource(() => now).getEvents();
      expect(events.map((e) => e.id), [
        'ev-social',
        'ev-flutter',
        'ev-ia',
        'ev-rockets',
        'ev-gamejam',
      ]);
      // The demo days are UTC dates, as before.
      expect(events.first.toDomain().startsAt, DateTime.utc(2026, 12, 1, 21));
    });

    test(
      'signing up counts the member once; unknown ids are refused',
      () async {
        final ds = EventsMockDataSource(() => now);
        final on = await ds.setAttending('ev-social', attending: true);
        expect(on.attending, isTrue);
        expect(on.attendeesCount, 19);
        final again = await ds.setAttending('ev-social', attending: true);
        expect(again.attendeesCount, 19);
        await expectLater(
          ds.setAttending('nope', attending: true),
          throwsA(
            isA<ApiRefusal>().having((r) => r.code, 'code', 'event_not_found'),
          ),
        );
      },
    );
  });
}
