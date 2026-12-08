import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/dtos/event_dto.dart';
import 'package:multitec_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

import '../../../../helpers/mt_api_mock.dart';

class MockEventsDataSource extends Mock implements EventsRemoteDataSource {}

void main() {
  late MockEventsDataSource ds;
  late EventsRepositoryImpl repo;

  setUp(() {
    ds = MockEventsDataSource();
    repo = EventsRepositoryImpl(ds);
  });

  test('getEvents maps the DTOs', () async {
    when(ds.getEvents).thenAnswer(
      (_) async => [
        const EventDto(
          id: 'a',
          title: 'A',
          startsAt: '2026-12-10T18:00',
          category: 'social',
        ),
      ],
    );
    final events = (await repo.getEvents()).tryGetSuccess()!;
    expect(events.single.category, EventCategory.social);
    expect(events.single.startsAt, DateTime(2026, 12, 10, 18));
  });

  test('getEvents turns a network error into a Failure', () async {
    when(ds.getEvents).thenThrow(const SocketException('down'));
    final failure = (await repo.getEvents()).tryGetError();
    expect(failure, isA<NetworkFailure>());
  });

  test('a refusal is an AppFailure with its code', () async {
    when(
      () => ds.setAttending('a', attending: true),
    ).thenThrow(ApiRefusal('not_available'));
    final failure = (await repo.setAttending(
      'a',
      attending: true,
    )).tryGetError();
    expect(failure, isA<AppFailure>());
    expect(failure?.code, 'not_available');
  });

  test('setAttending maps the updated event', () async {
    when(() => ds.setAttending('a', attending: true)).thenAnswer(
      (_) async => const EventDto(
        id: 'a',
        title: 'A',
        startsAt: '2026-12-10T18:00',
        attending: true,
        attendeesCount: 3,
      ),
    );
    final e = (await repo.setAttending('a', attending: true)).tryGetSuccess()!;
    expect(e.attending, isTrue);
    expect(e.attendeesCount, 3);
  });
  group('repositories on the member API', () {
    test('events', () async {
      final repo = EventsRepositoryImpl(
        EventsRemoteDataSource(
          apiWith({
            EventsRemoteDataSource.eventsPath: {
              'events': [
                {
                  'id': 'taller-x',
                  'title': 'Taller X',
                  'starts_at': '2026-12-10T18:00',
                  'ends_at': null,
                  'category': 'workshop',
                  'image_url': null,
                  'signup_url': 'https://example.org/x',
                },
                {
                  'id': 'otro',
                  'title': 'Otro',
                  'starts_at': '2026-12-11',
                  'category': 'nueva',
                },
              ],
            },
          }),
        ),
      );
      final events = (await repo.getEvents()).tryGetSuccess()!;
      expect(events.first.category, EventCategory.workshop);
      expect(events.first.startsAt, DateTime(2026, 12, 10, 18));
      expect(events.first.signupUrl?.host, 'example.org');
      expect(events.last.category, EventCategory.talk);
      expect(
        (await repo.setAttending('otro', attending: true)).isError(),
        isTrue,
      );
    });
  });
}
