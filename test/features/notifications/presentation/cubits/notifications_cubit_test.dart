import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notification_filter.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_state.dart';

class _Get extends Mock implements GetNotificationsUseCase {}

class _MarkAll extends Mock implements MarkAllNotificationsReadUseCase {}

AppNotification _notice(
  String id,
  NotificationKind kind, {
  bool unread = true,
}) => AppNotification(
  id: id,
  kind: kind,
  title: id,
  detail: '',
  at: DateTime(2026, 11, 27),
  unread: unread,
);

void main() {
  late _Get get;
  late _MarkAll markAll;
  final now = DateTime(2026, 11, 28, 10);
  const failure = NetworkFailure();
  final charge = _notice('charge', NotificationKind.charge);
  final payment = _notice('payment', NotificationKind.payment, unread: false);
  final event = _notice('event', NotificationKind.event);
  final board = _notice('board', NotificationKind.board);
  final application = _notice('application', NotificationKind.application);
  final all = [charge, payment, event, board, application];
  final loaded = NotificationsState(
    status: RequestStatus.success,
    items: all,
    lastUpdated: now,
  );

  setUp(() {
    get = _Get();
    markAll = _MarkAll();
  });

  NotificationsCubit build() => NotificationsCubit(
    getNotifications: get,
    markAllRead: markAll,
    clock: () => now,
  );

  test('starts empty on every notice', () {
    final cubit = build();
    expect(cubit.state, const NotificationsState());
    expect(cubit.state.filter, NotificationFilter.all);
    cubit.close();
  });

  test('unread counts and each filter keeps its kinds', () {
    expect(loaded.unread, 4);
    expect(loaded.visible, all);
    expect(loaded.copyWith(filter: NotificationFilter.charges).visible, [
      charge,
      payment,
    ]);
    expect(loaded.copyWith(filter: NotificationFilter.events).visible, [event]);
    expect(loaded.copyWith(filter: NotificationFilter.board).visible, [
      board,
      application,
    ]);
  });

  blocTest<NotificationsCubit, NotificationsState>(
    'load: loading, then the inbox stamped with the clock',
    setUp: () => when(() => get()).thenAnswer((_) async => Success(all)),
    build: build,
    act: (c) => c.load(),
    expect: () => [
      const NotificationsState(status: RequestStatus.loading),
      loaded,
    ],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'load failure keeps the last inbox',
    setUp: () =>
        when(() => get()).thenAnswer((_) async => const Error(failure)),
    build: build,
    seed: () => loaded,
    act: (c) => c.load(),
    expect: () => [
      loaded.copyWith(status: RequestStatus.loading),
      loaded.copyWith(status: RequestStatus.failure, failure: failure),
    ],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'setFilter changes the filter',
    build: build,
    seed: () => loaded,
    act: (c) => c.setFilter(NotificationFilter.events),
    expect: () => [loaded.copyWith(filter: NotificationFilter.events)],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'markAllRead leaves nothing unread',
    setUp: () =>
        when(() => markAll()).thenAnswer((_) async => const Success(unit)),
    build: build,
    seed: () => loaded,
    act: (c) => c.markAllRead(),
    verify: (c) {
      expect(c.state.unread, 0);
      expect(c.state.items.map((n) => n.id), all.map((n) => n.id));
      verify(() => markAll()).called(1);
    },
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'markAllRead failure keeps the inbox and the failure',
    setUp: () =>
        when(() => markAll()).thenAnswer((_) async => const Error(failure)),
    build: build,
    seed: () => loaded,
    act: (c) => c.markAllRead(),
    expect: () => [loaded.copyWith(failure: failure)],
  );

  test('a load that ends after a newer one is dropped '
      '(a reload after a language switch)', () async {
    final answers = <Completer<Result<List<AppNotification>, Failure>>>[];
    when(() => get()).thenAnswer((_) {
      final c = Completer<Result<List<AppNotification>, Failure>>();
      answers.add(c);
      return c.future;
    });
    final cubit = build();

    final first = cubit.load();
    final second = cubit.load();
    answers[1].complete(Success(all));
    await second;
    answers[0].complete(const Error(failure));
    await first;

    expect(cubit.state, loaded);
    await cubit.close();
  });
}
