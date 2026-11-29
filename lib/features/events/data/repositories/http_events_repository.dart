import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

/// `GET /v1/events`: the public agenda of multitecua.com.
class HttpEventsRepository implements EventsRepository {
  HttpEventsRepository(this._api);

  final NetworkService _api;

  static bool _midnight(DateTime d) => d.hour == 0 && d.minute == 0;

  /// Date-only sources: `all_day` from the server, or (older servers) a
  /// start with no time, or at 00:00 with no end or an end at 00:00/23:59.
  static bool _isAllDay(Map<String, dynamic> j, DateTime start, DateTime? end) {
    final flag = j['all_day'];
    if (flag is bool) return flag;
    final raw = j['starts_at'] as String;
    if (!raw.contains('T')) return true;
    if (!_midnight(start)) return false;
    return end == null ||
        _midnight(end) ||
        (end.hour == 23 && end.minute == 59);
  }

  /// A relative image address (served by the member API itself, so CORS
  /// cannot block it) is resolved against the API origin.
  static Uri? _image(Object? raw) {
    final uri = parseUri(raw);
    if (uri == null || uri.hasScheme || !Environment.hasMtApi) return uri;
    return Uri.parse(Environment.apiBaseUrl).resolveUri(uri);
  }

  static final _yearMonth = RegExp(r'^(\d{4})-(\d{2})$');

  /// `2027-01` (a month, no day) is the first of that month.
  static DateTime _start(String raw) {
    final m = _yearMonth.firstMatch(raw);
    if (m == null) return DateTime.parse(raw);
    return DateTime(int.parse(m[1]!), int.parse(m[2]!));
  }

  /// Provisional and month-only events are opt-in on the server; the app
  /// asks for them and labels them "Fecha por confirmar" (R2-functional 5).
  static const eventsPath = '/v1/events?include=tentative';

  static MtEvent fromJson(Map<String, dynamic> j) {
    final raw = j['starts_at'] as String;
    final start = _start(raw);
    final end = parseDate(j['ends_at']);
    final monthOnly =
        j['date_precision'] == 'month' || _yearMonth.hasMatch(raw);
    return MtEvent(
      id: j['id'] as String,
      title: j['title'] as String,
      startsAt: start,
      endsAt: end,
      allDay: monthOnly || _isAllDay(j, start, end),
      tentative: j['tentative'] as bool? ?? false,
      monthOnly: monthOnly,
      category:
          EventCategory.values
              .where((c) => c.name == j['category'])
              .firstOrNull ??
          EventCategory.talk,
      location: j['location'] as String?,
      summary: j['summary'] as String?,
      imageUrl: _image(j['image_url']),
      signupUrl: parseUri(j['signup_url']),
      free: j['free'] as bool? ?? false,
      attending: j['attending'] as bool? ?? false,
      attendeesCount: (j['attendees_count'] as num?)?.toInt(),
    );
  }

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() => guardAsync(
    () async =>
        (await _api.getList(eventsPath, 'events')).map(fromJson).toList(),
    hint: 'HttpEventsRepository.getEvents',
  );

  /// Sign-up in the app does not exist yet (the button is hidden).
  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) async => const Error(AppFailure(code: 'not_available'));
}
