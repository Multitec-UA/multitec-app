import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

/// An events repository that answers [events]; RSVP is not available.
class FixedEventsRepo implements EventsRepository {
  FixedEventsRepo(this.events);
  final List<MtEvent> events;

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() async => Success(events);

  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) async => const Error(AppFailure(code: 'not_available'));
}

/// A talk called "Evento [id]" starting at [start].
MtEvent testEvent(
  String id,
  DateTime start, {
  DateTime? end,
  bool allDay = false,
}) => MtEvent(
  id: id,
  title: 'Evento $id',
  startsAt: start,
  endsAt: end,
  allDay: allDay,
  category: EventCategory.talk,
);
