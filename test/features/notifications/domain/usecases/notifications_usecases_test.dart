import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';

class _Repo extends Mock implements NotificationsRepository {}

void main() {
  late _Repo repo;
  const failure = NetworkFailure();
  final notice = AppNotification(
    id: 'n1',
    kind: NotificationKind.event,
    title: 'Game jam',
    detail: 'Mañana',
    at: DateTime(2026, 11, 27),
    unread: true,
  );

  setUp(() => repo = _Repo());

  group('GetNotificationsUseCase', () {
    test('returns the inbox from the repository', () async {
      when(repo.getNotifications).thenAnswer((_) async => Success([notice]));
      final r = await GetNotificationsUseCase(repo)();
      expect(r.tryGetSuccess(), [notice]);
    });

    test('passes a failure through', () async {
      when(repo.getNotifications).thenAnswer((_) async => const Error(failure));
      final r = await GetNotificationsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('MarkAllNotificationsReadUseCase', () {
    test('asks the repository to mark everything read', () async {
      when(repo.markAllRead).thenAnswer((_) async => const Success(unit));
      final r = await MarkAllNotificationsReadUseCase(repo)();
      expect(r.isSuccess(), isTrue);
      verify(repo.markAllRead).called(1);
    });

    test('passes a failure through', () async {
      when(repo.markAllRead).thenAnswer((_) async => const Error(failure));
      final r = await MarkAllNotificationsReadUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });
}
