import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_state.dart';

class _GetEvents extends Mock implements GetEventsUseCase {}

class _SetAttending extends Mock implements SetAttendingUseCase {}

void main() {
  late _GetEvents getEvents;
  late _SetAttending setAttending;
  final now = DateTime(2026, 11, 28, 10);
  const failure = NetworkFailure();
  final jam = MtEvent(
    id: 'e1',
    title: 'Game jam',
    startsAt: DateTime(2026, 12, 5),
    category: EventCategory.gamejam,
  );
  final talk = MtEvent(
    id: 'e2',
    title: 'Charla',
    startsAt: DateTime(2026, 12, 9),
    category: EventCategory.talk,
  );
  final loaded = AgendaState(
    status: RequestStatus.success,
    events: [jam, talk],
    lastUpdated: now,
  );

  setUp(() {
    getEvents = _GetEvents();
    setAttending = _SetAttending();
  });

  AgendaCubit build() => AgendaCubit(
    getEvents: getEvents,
    setAttending: setAttending,
    clock: () => now,
  );

  test('starts with nothing loaded', () {
    final cubit = build();
    expect(cubit.state, const AgendaState());
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.hasData, isFalse);
    cubit.close();
  });

  group('derived values', () {
    test('visible follows the filter; byId finds an event', () {
      expect(loaded.visible, [jam, talk]);
      expect(loaded.copyWith(filter: EventCategory.talk).visible, [talk]);
      expect(loaded.byId('e2'), talk);
      expect(loaded.byId('nope'), isNull);
    });

    test('loading and error only without data; stale with data', () {
      const loading = AgendaState(status: RequestStatus.loading);
      expect(loading.isLoading, isTrue);
      expect(loaded.copyWith(status: RequestStatus.loading).isLoading, isFalse);
      const error = AgendaState(status: RequestStatus.failure);
      expect(error.isError, isTrue);
      expect(error.isStale, isFalse);
      final stale = loaded.copyWith(status: RequestStatus.failure);
      expect(stale.isError, isFalse);
      expect(stale.isStale, isTrue);
    });
  });

  blocTest<AgendaCubit, AgendaState>(
    'load: loading, then the events stamped with the clock',
    setUp: () =>
        when(() => getEvents()).thenAnswer((_) async => Success([jam, talk])),
    build: build,
    act: (c) => c.load(),
    expect: () => [const AgendaState(status: RequestStatus.loading), loaded],
  );

  blocTest<AgendaCubit, AgendaState>(
    'load failure keeps the last good events',
    setUp: () =>
        when(() => getEvents()).thenAnswer((_) async => const Error(failure)),
    build: build,
    seed: () => loaded,
    act: (c) => c.load(),
    expect: () => [
      loaded.copyWith(status: RequestStatus.loading),
      loaded.copyWith(status: RequestStatus.failure, failure: failure),
    ],
  );

  blocTest<AgendaCubit, AgendaState>(
    'load clears the previous failure',
    setUp: () =>
        when(() => getEvents()).thenAnswer((_) async => Success([jam, talk])),
    build: build,
    seed: () =>
        const AgendaState(status: RequestStatus.failure, failure: failure),
    act: (c) => c.load(),
    expect: () => [const AgendaState(status: RequestStatus.loading), loaded],
  );

  blocTest<AgendaCubit, AgendaState>(
    'setFilter sets and clears the category',
    build: build,
    seed: () => loaded,
    act: (c) => c
      ..setFilter(EventCategory.talk)
      ..setFilter(null),
    expect: () => [loaded.copyWith(filter: EventCategory.talk), loaded],
  );

  blocTest<AgendaCubit, AgendaState>(
    'toggleAttending: busy on that event, then the event updated',
    setUp: () => when(
      () => setAttending('e1', attending: true),
    ).thenAnswer((_) async => Success(jam.copyWith(attending: true))),
    build: build,
    seed: () => loaded,
    act: (c) => c.toggleAttending('e1'),
    expect: () => [
      loaded.copyWith(busyId: 'e1'),
      loaded.copyWith(events: [jam.copyWith(attending: true), talk]),
    ],
    verify: (_) => verify(() => setAttending('e1', attending: true)).called(1),
  );

  blocTest<AgendaCubit, AgendaState>(
    'toggleAttending takes the name off an event already signed up',
    setUp: () => when(
      () => setAttending('e1', attending: false),
    ).thenAnswer((_) async => Success(jam)),
    build: build,
    seed: () => loaded.copyWith(events: [jam.copyWith(attending: true), talk]),
    act: (c) => c.toggleAttending('e1'),
    expect: () => [
      loaded.copyWith(
        events: [jam.copyWith(attending: true), talk],
        busyId: 'e1',
      ),
      loaded,
    ],
  );

  blocTest<AgendaCubit, AgendaState>(
    'toggleAttending failure frees the event and keeps the failure',
    setUp: () => when(
      () => setAttending('e1', attending: true),
    ).thenAnswer((_) async => const Error(failure)),
    build: build,
    seed: () => loaded,
    act: (c) => c.toggleAttending('e1'),
    expect: () => [
      loaded.copyWith(busyId: 'e1'),
      loaded.copyWith(failure: failure),
    ],
  );

  blocTest<AgendaCubit, AgendaState>(
    'toggleAttending does nothing for an unknown event or while busy',
    build: build,
    seed: () => loaded.copyWith(busyId: 'e2'),
    act: (c) => c
      ..toggleAttending('nope')
      ..toggleAttending('e1'),
    expect: () => <AgendaState>[],
    verify: (_) => verifyNever(
      () => setAttending(any(), attending: any(named: 'attending')),
    ),
  );

  test('a load that ends after a newer one is dropped', () async {
    final answers = <Completer<Result<List<MtEvent>, Failure>>>[];
    when(() => getEvents()).thenAnswer((_) {
      final c = Completer<Result<List<MtEvent>, Failure>>();
      answers.add(c);
      return c.future;
    });
    final cubit = build();

    final first = cubit.load();
    final second = cubit.load();
    answers[1].complete(Success([jam, talk]));
    await second;
    answers[0].complete(const Success([]));
    await first;

    expect(cubit.state, loaded);
    await cubit.close();
  });
}
