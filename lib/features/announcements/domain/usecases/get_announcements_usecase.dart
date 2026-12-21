import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';

class GetAnnouncementsUseCase {
  const GetAnnouncementsUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<List<Announcement>, Failure>> call() =>
      _repository.getAnnouncements();
}
