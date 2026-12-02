import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';

abstract class SettingsRepository {
  Future<ThemePreference> getThemeMode();
  Future<void> saveThemeMode(ThemePreference mode);

  /// Null: follow the phone's language.
  Future<LanguagePreference?> getLanguage();
  Future<void> saveLanguage(LanguagePreference? language);
}
