import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Newest first. Read state is kept in memory for this session.
class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._dataSource);

  final NotificationsRemoteDataSource _dataSource;
  bool _allRead = false;

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() =>
      guardAsync(
        () async => [
          for (final n in await _dataSource.getNotifications())
            if (_allRead) n.toDomain().read() else n.toDomain(),
        ]..sort((a, b) => b.at.compareTo(a.at)),
        hint: 'NotificationsRepository.getNotifications',
      );

  @override
  Future<Result<Unit, Failure>> markAllRead() async {
    _allRead = true;
    return const Success(unit);
  }
}
