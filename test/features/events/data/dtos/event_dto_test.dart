import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/dtos/event_dto.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

void main() {
  group('EventDto.toDomain', () {
    test('reads every field of the API', () {
      final e = EventDto.fromJson({
        'id': 'taller-x',
        'title': 'Taller X',
        'starts_at': '2026-12-10T18:00',
        'ends_at': '2026-12-10T20:00',
        'category': 'workshop',
        'location': 'EPS',
        'summary': 'Resumen',
        'image_url': 'https://example.org/i.png',
        'signup_url': 'https://example.org/x',
        'free': true,
        'attending': true,
        'attendees_count': 4,
      }).toDomain();
      expect(e.id, 'taller-x');
      expect(e.title, 'Taller X');
      expect(e.startsAt, DateTime(2026, 12, 10, 18));
      expect(e.endsAt, DateTime(2026, 12, 10, 20));
      expect(e.allDay, isFalse);
      expect(e.category, EventCategory.workshop);
      expect(e.location, 'EPS');
      expect(e.summary, 'Resumen');
      expect(e.imageUrl, Uri.parse('https://example.org/i.png'));
      expect(e.signupUrl?.host, 'example.org');
      expect(e.free, isTrue);
      expect(e.attending, isTrue);
      expect(e.attendeesCount, 4);
    });

    test('an unknown category is a talk; missing flags are false', () {
      final e = EventDto.fromJson({
        'id': 'b',
        'title': 'B',
        'starts_at': '2026-12-11T10:00',
        'category': 'nueva',
      }).toDomain();
      expect(e.category, EventCategory.talk);
      expect(e.free, isFalse);
      expect(e.attending, isFalse);
      expect(e.tentative, isFalse);
      expect(e.monthOnly, isFalse);
    });

    test('a relative image is resolved against the API origin', () {
      final dto = EventDto.fromJson({
        'id': 'c',
        'title': 'C',
        'starts_at': '2026-12-11T10:00',
        'image_url': '/media/c.png',
      });
      expect(dto.toDomain().imageUrl, Uri.parse('/media/c.png'));
      expect(
        dto.toDomain(apiBase: Uri.parse('https://api.example.org/')).imageUrl,
        Uri.parse('https://api.example.org/media/c.png'),
      );
    });

    test('a start that is not text is a format error', () {
      expect(
        () => EventDto.fromJson({'id': 'd', 'title': 'D', 'starts_at': 1}),
        throwsA(isA<TypeError>()),
      );
    });
  });
  group('events', () {
    test('a date-only event is all day, with or without the server flag', () {
      final flagged = EventDto.fromJson({
        'id': 'a',
        'title': 'A',
        'starts_at': '2026-11-26T00:00',
        'ends_at': '2026-12-03T23:59',
        'all_day': true,
      }).toDomain();
      final dateOnly = EventDto.fromJson({
        'id': 'b',
        'title': 'B',
        'starts_at': '2026-10-06',
      }).toDomain();
      // Older servers: midnight start and midnight end (inclusive day).
      final oldShape = EventDto.fromJson({
        'id': 'c',
        'title': 'C',
        'starts_at': '2026-11-26T00:00',
        'ends_at': '2026-12-03T00:00',
      }).toDomain();
      final timed = EventDto.fromJson({
        'id': 'd',
        'title': 'D',
        'starts_at': '2026-12-02T18:30',
        'all_day': false,
      }).toDomain();
      expect(flagged.allDay, isTrue);
      expect(dateOnly.allDay, isTrue);
      expect(oldShape.allDay, isTrue);
      expect(timed.allDay, isFalse);
      expect(eventTime(timed), '18:30');
      expect(eventTime(flagged), '');
    });
  });
  group('events', () {
    test('unknown attendees stay unknown (null), not "nobody"', () {
      final e = EventDto.fromJson({
        'id': 'a',
        'title': 'A',
        'starts_at': '2026-12-02T18:30',
        'attendees_count': null,
      }).toDomain();
      expect(e.attendeesCount, isNull);
    });
  });

  // R2-functional 5: provisional and month-only events.
  group('events with a date to confirm', () {
    test('the API fields are read; a month is never a day', () {
      final month = EventDto.fromJson({
        'id': 'explorer',
        'title': 'Explorer',
        'starts_at': '2027-01',
        'tentative': true,
        'date_precision': 'month',
      }).toDomain();
      expect(month.monthOnly, isTrue);
      expect(month.tentative, isTrue);
      expect(month.startsAt, DateTime(2027));
      // Over only when January is over.
      expect(month.isPast(DateTime(2027, 1, 20)), isFalse);
      expect(month.isPast(DateTime(2027, 2)), isTrue);
      final day = EventDto.fromJson({
        'id': 'feria',
        'title': 'Feria',
        'starts_at': '2026-12-10',
        'tentative': true,
      }).toDomain();
      expect(day.tentative, isTrue);
      expect(day.monthOnly, isFalse);
    });
  });

  // R2-functional 5: provisional and month-only events.
  group('events with a date to confirm', () {
    test("the server's month shape (F4): first day, last day, precision", () {
      final e = EventDto.fromJson({
        'id': 'explorer',
        'title': 'Explorer',
        'starts_at': '2027-01-01T00:00',
        'ends_at': '2027-01-31T23:59',
        'all_day': true,
        'tentative': false,
        'date_precision': 'month',
      }).toDomain();
      expect(e.monthOnly, isTrue);
      expect(e.dateUnconfirmed, isTrue);
      expect(e.isPast(DateTime(2027, 1, 31, 12)), isFalse);
      expect(EventsRemoteDataSource.eventsPath, contains('include=tentative'));
    });
  });
}
