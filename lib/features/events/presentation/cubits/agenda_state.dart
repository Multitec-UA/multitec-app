import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

part 'agenda_state.freezed.dart';

@freezed
abstract class AgendaState with _$AgendaState {
  const factory AgendaState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(<MtEvent>[]) List<MtEvent> events,

    /// Null shows every category.
    EventCategory? filter,
    DateTime? lastUpdated,
    Failure? failure,

    /// Event whose RSVP is being saved.
    String? busyId,
  }) = _AgendaState;

  const AgendaState._();

  List<MtEvent> get visible => filter == null
      ? events
      : events.where((e) => e.category == filter).toList();

  bool get hasData => lastUpdated != null;
  bool get isLoading => status.isLoading && !hasData;
  bool get isError => status.isFailure && !hasData;
  bool get isStale => status.isFailure && hasData;

  MtEvent? byId(String id) => events.where((e) => e.id == id).firstOrNull;
}
