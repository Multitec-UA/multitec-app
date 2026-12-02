import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';

class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  AnnouncementsRepositoryImpl(this._dataSource);

  final AnnouncementsRemoteDataSource _dataSource;

  @override
  Future<Result<List<Announcement>, Failure>> getAnnouncements() => guardAsync(
    () async => [
      for (final a in await _dataSource.getAnnouncements()) a.toDomain(),
    ],
    hint: 'AnnouncementsRepository.getAnnouncements',
  );
}
