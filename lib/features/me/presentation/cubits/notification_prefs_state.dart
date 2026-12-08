import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';

part 'notification_prefs_state.freezed.dart';

@freezed
abstract class NotificationPrefsState with _$NotificationPrefsState {
  const factory NotificationPrefsState({
    /// Status of reading the saved switches.
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(NotificationPrefs()) NotificationPrefs prefs,
    Failure? failure,

    /// Why the last change could not be saved; the switch went back.
    Failure? saveFailure,
  }) = _NotificationPrefsState;

  const NotificationPrefsState._();

  bool get charges => prefs.charges;
  bool get events => prefs.events;
  bool get claude => prefs.claude;
}
