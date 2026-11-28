import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';

class DemoAnnouncementsRepository implements AnnouncementsRepository {
  DemoAnnouncementsRepository(this._clock);

  final Clock _clock;

  @override
  Future<Result<List<Announcement>, Failure>> getAnnouncements() async {
    final now = _clock().dateOnly;
    return Success([
      Announcement(
        id: 'an-1',
        title: 'Abierta la inscripción a la Game Jam',
        summary: 'Las plazas se asignan por orden de inscripción.',
        publishedAt: now.subtract(const Duration(days: 1)),
        url: Uri.parse('https://example.invalid/gamejam'),
      ),
      Announcement(
        id: 'an-2',
        title: 'Nuevo horario de la sala de estudio',
        summary: 'De lunes a viernes, de 9:00 a 21:00.',
        publishedAt: now.subtract(const Duration(days: 6)),
      ),
      Announcement(
        id: 'an-3',
        title: 'Acta de la reunión de la junta',
        summary: 'Resumen de los acuerdos del último trimestre.',
        publishedAt: now.subtract(const Duration(days: 9)),
        boardOnly: true,
      ),
    ]);
  }
}
