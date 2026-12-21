import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_language_usecase.dart';

/// The app's language: null follows the phone's language.
class LocaleCubit extends SafeCubit<Locale?> {
  LocaleCubit({
    required GetLanguageUseCase getLanguage,
    required SaveLanguageUseCase saveLanguage,
  }) : _getLanguage = getLanguage,
       _saveLanguage = saveLanguage,
       super(null);

  final GetLanguageUseCase _getLanguage;
  final SaveLanguageUseCase _saveLanguage;

  /// Reads the saved language; the phone's language stays when it cannot be
  /// read.
  Future<void> init() async {
    final r = await _getLanguage();
    r.when(
      (saved) => emit(
        saved == null ? null : Locale(saved.languageCode, saved.countryCode),
      ),
      (_) {},
    );
  }

  /// Shows the language at once, then saves it. A failed save keeps the
  /// language on screen for this session.
  Future<void> setLocale(Locale locale) async {
    emit(locale);
    await _saveLanguage(
      LanguagePreference(locale.languageCode, locale.countryCode),
    );
  }
}
