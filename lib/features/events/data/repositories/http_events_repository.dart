import 'package:multiple_result/multiple_result.dart';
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

  static MtEvent fromJson(Map<String, dynamic> j) => MtEvent(
    id: j['id'] as String,
    title: j['title'] as String,
    startsAt: DateTime.parse(j['starts_at'] as String),
    endsAt: parseDate(j['ends_at']),
    category:
        EventCategory.values
            .where((c) => c.name == j['category'])
            .firstOrNull ??
        EventCategory.talk,
    location: j['location'] as String?,
    summary: j['summary'] as String?,
    imageUrl: parseUri(j['image_url']),
    signupUrl: parseUri(j['signup_url']),
    free: j['free'] as bool? ?? false,
    attending: j['attending'] as bool? ?? false,
    attendeesCount: asInt(j['attendees_count']),
  );

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() => guardAsync(
    () async =>
        (await _api.getList('/v1/events', 'events')).map(fromJson).toList(),
    hint: 'HttpEventsRepository.getEvents',
  );

  /// Sign-up in the app does not exist yet (the button is hidden).
  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) async => const Error(AppFailure(code: 'not_available'));
}
