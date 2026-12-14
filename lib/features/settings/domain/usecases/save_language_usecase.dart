import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class SaveLanguageUseCase {
  const SaveLanguageUseCase(this._repository);

  final SettingsRepository _repository;

  /// Saves the chosen language; null follows the phone's language.
  Future<Result<Unit, Failure>> call(LanguagePreference? language) =>
      _repository.saveLanguage(language);
}
