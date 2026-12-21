import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

class GetEventsUseCase {
  const GetEventsUseCase(this._repository);

  final EventsRepository _repository;

  /// Whole calendar, ordered by start date.
  Future<Result<List<MtEvent>, Failure>> call() => _repository.getEvents();
}
