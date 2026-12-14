import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class GetLanguageUseCase {
  const GetLanguageUseCase(this._repository);

  final SettingsRepository _repository;

  /// The saved language; null to follow the phone's language.
  Future<Result<LanguagePreference?, Failure>> call() =>
      _repository.getLanguage();
}
