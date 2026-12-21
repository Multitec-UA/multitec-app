// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

part 'event_dto.freezed.dart';
part 'event_dto.g.dart';

/// One entry of `GET /v1/events`. [startsAt] is kept as sent: its shape
/// (a date, a date and time, or `2027-01`) says whether the event is all day
/// or only has a month.
@Freezed(toJson: false)
abstract class EventDto with _$EventDto {
  const factory EventDto({
    required String id,
    required String title,
    @JsonKey(name: 'starts_at') required String startsAt,
    @JsonKey(name: 'ends_at', fromJson: readDate) DateTime? endsAt,
    @JsonKey(name: 'all_day', fromJson: _readBool) bool? allDay,
    @JsonKey(name: 'date_precision', fromJson: readString)
    String? datePrecision,
    @Default(false) bool tentative,
    @JsonKey(fromJson: readString) String? category,
    String? location,
    String? summary,
    @JsonKey(name: 'image_url', fromJson: readUri) Uri? imageUrl,
    @JsonKey(name: 'signup_url', fromJson: readUri) Uri? signupUrl,
    @Default(false) bool free,
    @Default(false) bool attending,
    @JsonKey(name: 'attendees_count', fromJson: _readCount) int? attendeesCount,
  }) = _EventDto;

  const EventDto._();

  factory EventDto.fromJson(Map<String, dynamic> json) =>
      _$EventDtoFromJson(json);

  static final _yearMonth = RegExp(r'^(\d{4})-(\d{2})$');

  /// [apiBase] resolves a relative image address (served by the member API
  /// itself, so CORS cannot block it); null leaves it as sent.
  MtEvent toDomain({Uri? apiBase}) {
    final start = _start(startsAt);
    final monthOnly = datePrecision == 'month' || _yearMonth.hasMatch(startsAt);
    return MtEvent(
      id: id,
      title: title,
      startsAt: start,
      endsAt: endsAt,
      allDay: monthOnly || _isAllDay(start),
      tentative: tentative,
      monthOnly: monthOnly,
      category:
          EventCategory.values.where((c) => c.name == category).firstOrNull ??
          EventCategory.talk,
      location: location,
      summary: summary,
      imageUrl: _image(apiBase),
      signupUrl: signupUrl,
      free: free,
      attending: attending,
      attendeesCount: attendeesCount,
    );
  }

  /// `2027-01` (a month, no day) is the first of that month.
  static DateTime _start(String raw) {
    final m = _yearMonth.firstMatch(raw);
    if (m == null) return DateTime.parse(raw);
    return DateTime(int.parse(m[1]!), int.parse(m[2]!));
  }

  static bool _midnight(DateTime d) => d.hour == 0 && d.minute == 0;

  /// Date-only sources: `all_day` from the server, or (older servers) a
  /// start with no time, or at 00:00 with no end or an end at 00:00/23:59.
  bool _isAllDay(DateTime start) {
    final flag = allDay;
    if (flag != null) return flag;
    if (!startsAt.contains('T')) return true;
    if (!_midnight(start)) return false;
    final end = endsAt;
    return end == null ||
        _midnight(end) ||
        (end.hour == 23 && end.minute == 59);
  }

  Uri? _image(Uri? apiBase) {
    final uri = imageUrl;
    if (uri == null || uri.hasScheme || apiBase == null) return uri;
    return apiBase.resolveUri(uri);
  }
}

bool? _readBool(Object? raw) => raw is bool ? raw : null;

int? _readCount(Object? raw) => (raw as num?)?.toInt();
