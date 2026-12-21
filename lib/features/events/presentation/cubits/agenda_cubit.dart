import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_state.dart';

/// Events of the Agenda tab: filter, RSVP, last good data kept on failure.
class AgendaCubit extends SafeCubit<AgendaState> {
  AgendaCubit({
    required GetEventsUseCase getEvents,
    required SetAttendingUseCase setAttending,
    required Clock clock,
  }) : _getEvents = getEvents,
       _setAttending = setAttending,
       _clock = clock,
       super(const AgendaState());

  final GetEventsUseCase _getEvents;
  final SetAttendingUseCase _setAttending;
  final Clock _clock;

  Future<void> load() async {
    final run = startRun();
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final result = await _getEvents();
    // A newer load (pull to refresh) started meanwhile: its answer wins.
    if (!isLatestRun(run)) return;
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
    final result = await _setAttending(id, attending: !event.attending);
    result.when(
      (updated) => emit(
        state.copyWith(
          busyId: null,
          events: [
            for (final e in state.events)
              if (e.id == id) updated else e,
          ],
        ),
      ),
      (f) => emit(state.copyWith(busyId: null, failure: f)),
    );
  }
}
