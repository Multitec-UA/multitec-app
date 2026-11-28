import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

class AgendaState {
  const AgendaState({
    this.status = RequestStatus.initial,
    this.events = const [],
    this.filter,
    this.lastUpdated,
    this.failure,
    this.busyId,
  });

  final RequestStatus status;
  final List<MtEvent> events;

  /// Null shows every category.
  final EventCategory? filter;
  final DateTime? lastUpdated;
  final Failure? failure;

  /// Event whose RSVP is being saved.
  final String? busyId;

  List<MtEvent> get visible => filter == null
      ? events
      : events.where((e) => e.category == filter).toList();

  bool get hasData => lastUpdated != null;
  bool get isLoading => status.isLoading && !hasData;
  bool get isError => status.isFailure && !hasData;
  bool get isStale => status.isFailure && hasData;

  MtEvent? byId(String id) => events.where((e) => e.id == id).firstOrNull;

  AgendaState copyWith({
    RequestStatus? status,
    List<MtEvent>? events,
    Object? filter = _keep,
    DateTime? lastUpdated,
    Object? failure = _keep,
    Object? busyId = _keep,
  }) => AgendaState(
    status: status ?? this.status,
    events: events ?? this.events,
    filter: identical(filter, _keep) ? this.filter : filter as EventCategory?,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    busyId: identical(busyId, _keep) ? this.busyId : busyId as String?,
  );
}

const Object _keep = Object();

/// Events of the Agenda tab: filter, RSVP, last good data kept on failure.
class AgendaCubit extends SafeCubit<AgendaState> {
  AgendaCubit(this._repo, this._clock) : super(const AgendaState());

  final EventsRepository _repo;
  final Clock _clock;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final result = await _repo.getEvents();
    result.when(
      (list) => emit(
        state.copyWith(
          status: RequestStatus.success,
          events: list,
          lastUpdated: _clock(),
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }

  void setFilter(EventCategory? category) =>
      emit(state.copyWith(filter: category));

  /// Native RSVP: sign up or take the name off.
  Future<void> toggleAttending(String id) async {
    final event = state.byId(id);
    if (event == null || state.busyId != null) return;
    emit(state.copyWith(busyId: id));
    final result = await _repo.setAttending(id, attending: !event.attending);
    result.when(
      (updated) => emit(
        state.copyWith(
          busyId: null,
          events: [for (final e in state.events) e.id == id ? updated : e],
        ),
      ),
      (f) => emit(state.copyWith(busyId: null, failure: f)),
    );
  }
}
