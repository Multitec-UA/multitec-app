import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';

class EventsRepositoryImpl implements EventsRepository {
  /// [apiBase] resolves relative image addresses (the member API origin).
  EventsRepositoryImpl(this._dataSource, {Uri? apiBase}) : _apiBase = apiBase;

  final EventsRemoteDataSource _dataSource;
  final Uri? _apiBase;

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() => guardAsync(
    () async => [
      for (final e in await _dataSource.getEvents())
        e.toDomain(apiBase: _apiBase),
    ],
    hint: 'EventsRepository.getEvents',
  );

  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) => guardRefusable(
    () async => (await _dataSource.setAttending(
      eventId,
      attending: attending,
    )).toDomain(apiBase: _apiBase),
    hint: 'EventsRepository.setAttending',
  );
}
