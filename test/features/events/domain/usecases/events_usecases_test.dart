import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';

class _Repo extends Mock implements EventsRepository {}

void main() {
  late _Repo repo;
  const failure = NetworkFailure();
  final event = MtEvent(
    id: 'e1',
    title: 'Game jam',
    startsAt: DateTime(2026, 12, 5),
    category: EventCategory.gamejam,
  );

  setUp(() => repo = _Repo());

  group('GetEventsUseCase', () {
    test('returns the calendar from the repository', () async {
      when(repo.getEvents).thenAnswer((_) async => Success([event]));
      final r = await GetEventsUseCase(repo)();
      expect(r.tryGetSuccess(), [event]);
      verify(repo.getEvents).called(1);
    });

    test('passes a failure through', () async {
      when(repo.getEvents).thenAnswer((_) async => const Error(failure));
      final r = await GetEventsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('SetAttendingUseCase', () {
    test('saves the RSVP of that event and returns it updated', () async {
      final updated = event.copyWith(attending: true);
      when(
        () => repo.setAttending('e1', attending: true),
      ).thenAnswer((_) async => Success(updated));
      final r = await SetAttendingUseCase(repo)('e1', attending: true);
      expect(r.tryGetSuccess(), updated);
      verify(() => repo.setAttending('e1', attending: true)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.setAttending('e1', attending: false),
      ).thenAnswer((_) async => const Error(failure));
      final r = await SetAttendingUseCase(repo)('e1', attending: false);
      expect(r.tryGetError(), failure);
    });
  });
}
