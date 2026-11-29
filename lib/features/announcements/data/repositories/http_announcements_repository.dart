import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';

/// `GET /v1/announcements`.
class HttpAnnouncementsRepository implements AnnouncementsRepository {
  HttpAnnouncementsRepository(this._api);

  final NetworkService _api;

  @override
  Future<Result<List<Announcement>, Failure>> getAnnouncements() => guardAsync(
    () async => [
      for (final a in await _api.getList('/v1/announcements', 'announcements'))
        Announcement(
          id: a['id'] as String,
          title: a['title'] as String,
          summary: a['summary'] as String? ?? '',
          publishedAt: DateTime.parse(a['published_at'] as String),
          url: parseUri(a['url']),
          boardOnly: a['board_only'] as bool? ?? false,
        ),
    ],
    hint: 'HttpAnnouncementsRepository.getAnnouncements',
  );
}
