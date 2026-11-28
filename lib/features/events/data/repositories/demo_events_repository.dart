import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

/// Fake events relative to the injected clock.
class DemoEventsRepository implements EventsRepository {
  DemoEventsRepository(this._clock) {
    final now = _clock().dateOnly;
    DateTime at(int days, int hour) =>
        now.add(Duration(days: days, hours: hour));
    _events = [
      MtEvent(
        id: 'ev-gamejam',
        title: 'Game Jam Alicante',
        startsAt: at(21, 17),
        endsAt: at(23, 15),
        category: EventCategory.gamejam,
        location: 'Parque Científico, UA',
        summary: '48 horas para crear un juego desde cero.',
        attendeesCount: 86,
      ),
      MtEvent(
        id: 'ev-talk',
        title: 'Charla: primeros pasos con Flutter',
        startsAt: at(6, 18),
        endsAt: at(6, 20),
        category: EventCategory.talk,
        location: 'EPS, aula 0.12',
        summary: 'Una app real, de cero a la tienda, en dos horas.',
        attendeesCount: 31,
        attending: true,
      ),
      MtEvent(
        id: 'ev-rockets',
        title: 'Lanzamiento de cohetes de agua',
        startsAt: at(12, 11),
        category: EventCategory.rockets,
        location: 'Campus de San Vicente',
        summary: 'Construimos y lanzamos cohetes con botellas.',
        attendeesCount: 24,
      ),
      MtEvent(
        id: 'ev-social',
        title: 'Cena de socios',
        startsAt: at(3, 21),
        category: EventCategory.social,
        location: 'Alicante centro',
        attendeesCount: 18,
      ),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  final Clock _clock;
  late List<MtEvent> _events;

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() async =>
      Success(List.unmodifiable(_events));

  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) async {
    final i = _events.indexWhere((e) => e.id == eventId);
    if (i < 0) return const Error(AppFailure(code: 'event_not_found'));
    final e = _events[i];
    if (e.attending == attending) return Success(e);
    final updated = e.copyWith(
      attending: attending,
      attendeesCount: e.attendeesCount + (attending ? 1 : -1),
    );
    _events = [..._events]..[i] = updated;
    return Success(updated);
  }
}
