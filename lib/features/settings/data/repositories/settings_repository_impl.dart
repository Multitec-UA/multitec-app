import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);
  final SettingsLocalDataSource _local;
  LanguagePreference? _language;

  @override
  LanguagePreference? get currentLanguage => _language;

  @override
  Future<ThemePreference> getThemeMode() async {
    final rawThemeMode = await _local.getThemeMode();
    switch (rawThemeMode) {
      case 'light':
        return ThemePreference.light;
      case 'dark':
        return ThemePreference.dark;
      case 'system':
      default:
        return ThemePreference.system;
    }
  }

  @override
  Future<void> saveThemeMode(ThemePreference mode) async {
    return _local.saveThemeMode(mode.name);
  }

  @override
  Future<LanguagePreference?> getLanguage() async {
    final rawLocale = await _local.getLocale();
    if (rawLocale == null || rawLocale.isEmpty) return _language = null;

    final parts = rawLocale.split('_');
    return _language = parts.length == 2
        ? LanguagePreference(parts[0], parts[1])
        : LanguagePreference(parts[0]);
  }

  @override
  Future<void> saveLanguage(LanguagePreference? language) {
    _language = language;
    if (language == null) return _local.saveLocale(null);

    final value = (language.countryCode?.isNotEmpty ?? false)
        ? '${language.languageCode}_${language.countryCode}'
        : language.languageCode;

    return _local.saveLocale(value);
  }
}
