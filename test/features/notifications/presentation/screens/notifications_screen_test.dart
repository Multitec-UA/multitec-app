import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';

import '../../../../helpers/pump_mt.dart';

class _FailingNotices implements NotificationsRepository {
  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      const Error(NetworkFailure(code: 'network_error'));

  @override
  Future<Result<Unit, Failure>> markAllRead() async =>
      const Error(NetworkFailure(code: 'network_error'));
}

class _FixedNotices implements NotificationsRepository {
  _FixedNotices(this.items);
  final List<AppNotification> items;

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      Success(items);

  @override
  Future<Result<Unit, Failure>> markAllRead() async => const Success(unit);
}

void main() {
  group('Avisos', () {
    testWidgets('one title, filters and mark as read', (tester) async {
      final cubit = demoNotificationsCubit();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider.value(value: cubit)],
      );
      // The title is only the app bar one.
      expect(find.text('AVISOS'), findsOneWidget);
      expect(cubit.state.unread, 2);
      await tester.tap(find.text('Eventos'));
      await tester.pump();
      expect(find.textContaining('Taller de Flutter'), findsOneWidget);
      expect(find.textContaining('Cobro de Claude'), findsNothing);
      await tester.tap(find.text('Marcar leídos'));
      await tester.pumpAndSettle();
      expect(cubit.state.unread, 0);
    });
  });
  group('partial failures', () {
    testWidgets('Avisos: a failed load is an error card, not an empty inbox', (
      tester,
    ) async {
      final cubit = NotificationsCubit(_FailingNotices(), testClock);
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider<NotificationsCubit>.value(value: cubit)],
      );
      expect(find.text('No se ha podido cargar'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('No hay avisos aquí.'), findsNothing);
    });
  });
  // R2-3 / R2-functional 2: calendar days, never "hoy" for a later date.
  group('Avisos dates', () {
    AppNotification notice(String id, DateTime at) => AppNotification(
      id: id,
      kind: NotificationKind.event,
      title: 'Aviso $id',
      detail: 'detalle',
      at: at,
    );

    testWidgets('today, tomorrow, a later day and the past', (tester) async {
      // testNow: Saturday 28 Nov 2026, 10:00.
      final cubit = NotificationsCubit(
        _FixedNotices([
          notice('a', DateTime(2026, 11, 28, 20)),
          notice('b', DateTime(2026, 11, 29, 9)),
          notice('c', DateTime(2026, 12, 2, 12)),
          notice('d', DateTime(2026, 11, 25, 12)),
        ]),
        testClock,
      );
      addTearDown(cubit.close);
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider.value(value: cubit)],
      );
      // A tall phone: all four rows on one screen.
      tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
      await tester.pumpAndSettle();
      expect(find.text('hoy'), findsOneWidget);
      expect(find.text('mañana'), findsOneWidget);
      expect(find.text('mié 2 dic'), findsOneWidget);
      expect(find.textContaining('hace 3'), findsOneWidget);
    });
  });
}
