import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/dtos/event_dto.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

/// The demo build's agenda: fake events relative to the injected clock.
/// Signing up lasts for the session.
class EventsMockDataSource implements EventsRemoteDataSource {
  EventsMockDataSource(Clock clock) {
    final now = clock().dateOnly;
    DateTime at(int days, int hour) =>
        now.add(Duration(days: days, hours: hour));
    EventDto event(
      String id,
      String title, {
      required DateTime startsAt,
      required EventCategory category,
      required String location,
      required String summary,
      required int attendeesCount,
      DateTime? endsAt,
      bool attending = false,
      bool free = false,
      Uri? signupUrl,
    }) => EventDto(
      id: id,
      title: title,
      // As the server sends it: a local date and time.
      startsAt: startsAt.toIso8601String(),
      endsAt: endsAt,
      allDay: false,
      category: category.name,
      location: location,
      summary: summary,
      attendeesCount: attendeesCount,
      attending: attending,
      free: free,
      signupUrl: signupUrl,
    );
    _events = [
      event(
        'ev-social',
        'Cena de socios',
        startsAt: at(3, 21),
        category: EventCategory.social,
        location: 'Alicante centro',
        summary: 'Una cena para conocernos fuera del aula.',
        attendeesCount: 18,
        free: true,
      ),
      event(
        'ev-flutter',
        'Taller de Flutter para principiantes',
        startsAt: at(6, 18),
        endsAt: at(6, 20),
        category: EventCategory.workshop,
        location: 'EPS, aula 0.04',
        summary: 'Tu primera app en dos horas. Trae tu portátil.',
        attendeesCount: 31,
        attending: true,
        free: true,
      ),
      event(
        'ev-ia',
        'IA aplicada: casos reales en la EPS',
        startsAt: at(9, 19),
        endsAt: at(9, 21),
        category: EventCategory.talk,
        location: 'Salón de actos',
        summary: 'Cuatro proyectos de la universidad que ya usan IA.',
        attendeesCount: 52,
        free: true,
      ),
      event(
        'ev-rockets',
        'Lanzamiento de cohetes de agua',
        startsAt: at(12, 11),
        category: EventCategory.rockets,
        location: 'Campus de San Vicente',
        summary: 'Construimos y lanzamos cohetes con botellas.',
        attendeesCount: 24,
        free: true,
      ),
      event(
        'ev-gamejam',
        'Game Jam Alicante 2027',
        startsAt: at(62, 17),
        endsAt: at(64, 15),
        category: EventCategory.gamejam,
        location: 'Parque Científico, UA',
        summary: '48 horas para crear un juego desde cero.',
        attendeesCount: 86,
        signupUrl: Uri.parse('https://example.invalid/eventbrite/gamejam'),
      ),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  late List<EventDto> _events;

  @override
  Future<List<EventDto>> getEvents() async => List.unmodifiable(_events);

  @override
  Future<EventDto> setAttending(
    String eventId, {
    required bool attending,
  }) async {
    final i = _events.indexWhere((e) => e.id == eventId);
    if (i < 0) throw const ApiRefusal('event_not_found');
    final e = _events[i];
    if (e.attending == attending) return e;
    final updated = e.copyWith(
      attending: attending,
      attendeesCount: (e.attendeesCount ?? 0) + (attending ? 1 : -1),
    );
    _events = [..._events]..[i] = updated;
    return updated;
  }
}
