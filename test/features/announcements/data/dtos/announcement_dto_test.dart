import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/announcements/data/dtos/announcement_dto.dart';

void main() {
  test('toDomain reads every field', () {
    final a = AnnouncementDto.fromJson({
      'id': 'a',
      'title': 'A',
      'summary': 'S',
      'published_at': '2026-11-01T10:00:00',
      'url': 'https://example.org/a',
      'board_only': true,
    }).toDomain();
    expect(a.id, 'a');
    expect(a.title, 'A');
    expect(a.summary, 'S');
    expect(a.publishedAt, DateTime(2026, 11, 1, 10));
    expect(a.url, Uri.parse('https://example.org/a'));
    expect(a.boardOnly, isTrue);
  });

  test('missing optional fields: empty summary, no url, not for the board', () {
    final a = AnnouncementDto.fromJson({
      'id': 'a',
      'title': 'A',
      'published_at': '2026-11-01',
      'url': '',
    }).toDomain();
    expect(a.summary, '');
    expect(a.url, isNull);
    expect(a.boardOnly, isFalse);
  });
}
