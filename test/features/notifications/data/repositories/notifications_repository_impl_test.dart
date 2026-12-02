import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/dtos/notification_dto.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';

class MockNotificationsDataSource extends Mock
    implements NotificationsRemoteDataSource {}

void main() {
  late MockNotificationsDataSource ds;
  late NotificationsRepositoryImpl repo;

  setUp(() {
    ds = MockNotificationsDataSource();
    repo = NotificationsRepositoryImpl(ds);
  });

  test('newest first; all read after markAllRead (this session)', () async {
    when(ds.getNotifications).thenAnswer(
      (_) async => [
        NotificationDto(id: 'old', at: DateTime(2026), unread: true),
        NotificationDto(id: 'new', at: DateTime(2026, 6), unread: true),
      ],
    );
    final list = (await repo.getNotifications()).tryGetSuccess()!;
    expect(list.map((n) => n.id), ['new', 'old']);
    expect(list.every((n) => n.unread), isTrue);

    expect((await repo.markAllRead()).isSuccess(), isTrue);
    final read = (await repo.getNotifications()).tryGetSuccess()!;
    expect(read.any((n) => n.unread), isFalse);
  });

  test('a network error is a Failure', () async {
    when(ds.getNotifications).thenThrow(const SocketException('down'));
    expect(
      (await repo.getNotifications()).tryGetError(),
      isA<NetworkFailure>(),
    );
  });
}
