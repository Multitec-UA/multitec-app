import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  test('remote: GET /v1/announcements, objects only', () async {
    final api = apiWith({
      '/v1/announcements': {
        'announcements': [
          {'id': 'a', 'title': 'A', 'published_at': '2026-11-01T10:00:00'},
          42,
        ],
      },
    });
    final list = await AnnouncementsRemoteDataSource(api).getAnnouncements();
    expect(list.single.id, 'a');
    verify(() => api.get<dynamic>('/v1/announcements')).called(1);
  });

  test(
    'mock: three notices relative to the clock, one for the board',
    () async {
      final list = await AnnouncementsMockDataSource(
        () => DateTime(2026, 11, 28, 10),
      ).getAnnouncements();
      expect(list.map((a) => a.id), ['an-1', 'an-2', 'an-3']);
      expect(list.first.publishedAt, DateTime.utc(2026, 11, 27));
      expect(list.where((a) => a.boardOnly).single.id, 'an-3');
    },
  );
}
