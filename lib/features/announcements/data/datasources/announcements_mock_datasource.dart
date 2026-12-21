import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/dtos/announcement_dto.dart';

/// The demo build's board notices, dated relative to the injected clock.
class AnnouncementsMockDataSource implements AnnouncementsRemoteDataSource {
  AnnouncementsMockDataSource(this._clock);

  final Clock _clock;

  @override
  Future<List<AnnouncementDto>> getAnnouncements() async {
    final now = _clock().dateOnly;
    return [
      AnnouncementDto(
        id: 'an-1',
        title: 'Abierta la inscripción a la Game Jam',
        summary: 'Las plazas se asignan por orden de inscripción.',
        publishedAt: now.subtract(const Duration(days: 1)),
        url: Uri.parse('https://example.invalid/gamejam'),
      ),
      AnnouncementDto(
        id: 'an-2',
        title: 'Nuevo horario de la sala de estudio',
        summary: 'De lunes a viernes, de 9:00 a 21:00.',
        publishedAt: now.subtract(const Duration(days: 6)),
      ),
      AnnouncementDto(
        id: 'an-3',
        title: 'Acta de la reunión de la junta',
        summary: 'Resumen de los acuerdos del último trimestre.',
        publishedAt: now.subtract(const Duration(days: 9)),
        boardOnly: true,
      ),
    ];
  }
}
