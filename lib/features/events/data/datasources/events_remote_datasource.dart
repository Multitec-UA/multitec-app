import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/events/data/dtos/event_dto.dart';

/// `GET /v1/events`: the public agenda of multitecua.com.
class EventsRemoteDataSource {
  EventsRemoteDataSource(this._api);

  final NetworkService _api;

  /// Provisional and month-only events are opt-in on the server; the app
  /// asks for them and labels them "Fecha por confirmar" (R2-functional 5).
  static const eventsPath = '/v1/events?include=tentative';

  Future<List<EventDto>> getEvents() async => [
    for (final e in await _api.getList(eventsPath, 'events'))
      EventDto.fromJson(e),
  ];

  /// Sign-up in the app does not exist yet (the button is hidden).
  Future<EventDto> setAttending(
    String eventId, {
    required bool attending,
  }) async => throw const ApiRefusal('not_available');
}
