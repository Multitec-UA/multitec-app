import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

class SetAttendingUseCase {
  const SetAttendingUseCase(this._repository);

  final EventsRepository _repository;

  /// Signs the member up for [eventId] or takes the name off; returns the
  /// event as saved.
  Future<Result<MtEvent, Failure>> call(
    String eventId, {
    required bool attending,
  }) => _repository.setAttending(eventId, attending: attending);
}
