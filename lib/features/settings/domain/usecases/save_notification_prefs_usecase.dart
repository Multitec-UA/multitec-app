import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class SaveNotificationPrefsUseCase {
  const SaveNotificationPrefsUseCase(this._repository);

  final SettingsRepository _repository;

  /// Saves the three switches together.
  Future<Result<Unit, Failure>> call(NotificationPrefs prefs) =>
      _repository.saveNotificationPrefs(prefs);
}
