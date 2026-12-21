import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

abstract class EventsRepository {
  /// Whole calendar, ordered by start date.
  Future<Result<List<MtEvent>, Failure>> getEvents();

  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  });
}
