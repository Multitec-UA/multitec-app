import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';

// ignore: one_member_abstracts
abstract class AnnouncementsRepository {
  Future<Result<List<Announcement>, Failure>> getAnnouncements();
}
