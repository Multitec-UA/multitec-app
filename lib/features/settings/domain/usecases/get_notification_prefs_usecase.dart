import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class GetNotificationPrefsUseCase {
  const GetNotificationPrefsUseCase(this._repository);

  final SettingsRepository _repository;

  /// The saved switches, or the defaults when none were saved.
  Future<Result<NotificationPrefs, Failure>> call() =>
      _repository.getNotificationPrefs();
}
