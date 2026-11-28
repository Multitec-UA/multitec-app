import 'package:freezed_annotation/freezed_annotation.dart';

part 'mt_event.freezed.dart';

enum EventCategory { gamejam, talk, rockets, social, workshop }

@freezed
abstract class MtEvent with _$MtEvent {
  const factory MtEvent({
    required String id,
    required String title,
    required DateTime startsAt,
    required EventCategory category,
    DateTime? endsAt,
    String? location,
    String? summary,
    Uri? imageUrl,

    /// Where to sign up when the event is not signed up in the app
    /// (Eventbrite, a form). Null means the RSVP is native.
    Uri? signupUrl,
    @Default(false) bool free,
    @Default(false) bool attending,
    @Default(0) int attendeesCount,
  }) = _MtEvent;
}
