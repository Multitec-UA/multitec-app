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

    /// Last moment of the event. For an all-day event, the last day
    /// (inclusive); its time does not matter.
    DateTime? endsAt,

    /// The source gives only dates, no time: show no "00:00".
    @Default(false) bool allDay,
    String? location,
    String? summary,
    Uri? imageUrl,

    /// Where to sign up when the event is not signed up in the app
    /// (Eventbrite, a form). Null means the RSVP is native.
    Uri? signupUrl,
    @Default(false) bool free,
    @Default(false) bool attending,

    /// Null when nobody knows (sign-up happens outside the app).
    int? attendeesCount,

    /// The organisers have not confirmed the date yet ("por confirmar" on
    /// multitecua.com).
    @Default(false) bool tentative,

    /// The source gives only a month (`2027-01`): [startsAt] is its first
    /// day, which must never be shown as the day.
    @Default(false) bool monthOnly,
  }) = _MtEvent;

  const MtEvent._();

  /// When the event is over: its end; the end of its last day for an
  /// all-day event; the end of its start day when it has no end (the server
  /// uses the same rule).
  DateTime get finishesAt {
    if (monthOnly && endsAt == null) {
      // The whole month: its last day, 23:59:59.
      return DateTime(startsAt.year, startsAt.month + 1, 0, 23, 59, 59);
    }
    final end = endsAt;
    if (end != null && !allDay) return end;
    final last = end ?? startsAt;
    return DateTime(last.year, last.month, last.day, 23, 59, 59);
  }

  bool isPast(DateTime now) => finishesAt.isBefore(now);

  /// The date may still move: show "Fecha por confirmar", no time and no
  /// calendar button, and keep it out of "Próximo evento".
  bool get dateUnconfirmed => tentative || monthOnly;

  /// An all-day event that runs over more than one calendar day.
  bool get isMultiDay {
    final end = endsAt;
    if (end == null) return false;
    return DateTime(end.year, end.month, end.day) !=
        DateTime(startsAt.year, startsAt.month, startsAt.day);
  }
}

/// Events not over yet at [now], soonest first.
List<MtEvent> upcomingEvents(Iterable<MtEvent> events, DateTime now) =>
    events.where((e) => !e.isPast(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

/// Events already over at [now], most recent first.
List<MtEvent> pastEvents(Iterable<MtEvent> events, DateTime now) =>
    events.where((e) => e.isPast(now)).toList()
      ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
