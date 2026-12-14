import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class SaveThemeModeUseCase {
  const SaveThemeModeUseCase(this._repository);

  final SettingsRepository _repository;

  /// Saves the chosen theme.
  Future<Result<Unit, Failure>> call(ThemePreference mode) =>
      _repository.saveThemeMode(mode);
}
