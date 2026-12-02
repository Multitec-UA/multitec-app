import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/events/data/dtos/event_dto.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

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
}
