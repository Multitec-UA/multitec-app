import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);
  final SettingsLocalDataSource _local;
  LanguagePreference? _language;

  @override
  LanguagePreference? get currentLanguage => _language;

  @override
  Future<Result<ThemePreference, Failure>> getThemeMode() =>
      guardAsync(() async {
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
      }, hint: 'SettingsRepository.getThemeMode');

  @override
  Future<Result<Unit, Failure>> saveThemeMode(ThemePreference mode) =>
      guardAsync(() async {
        await _local.saveThemeMode(mode.name);
        return unit;
      }, hint: 'SettingsRepository.saveThemeMode');

  @override
  Future<Result<LanguagePreference?, Failure>> getLanguage() =>
      guardAsync(() async {
        final rawLocale = await _local.getLocale();
        if (rawLocale == null || rawLocale.isEmpty) return _language = null;

        final parts = rawLocale.split('_');
        return _language = parts.length == 2
            ? LanguagePreference(parts[0], parts[1])
            : LanguagePreference(parts[0]);
      }, hint: 'SettingsRepository.getLanguage');

  @override
  Future<Result<Unit, Failure>> saveLanguage(LanguagePreference? language) {
    // Shown in [currentLanguage] before the write completes.
    _language = language;
    return guardAsync(() async {
      if (language == null) {
        await _local.saveLocale(null);
        return unit;
      }

      final value = (language.countryCode?.isNotEmpty ?? false)
          ? '${language.languageCode}_${language.countryCode}'
          : language.languageCode;

      await _local.saveLocale(value);
      return unit;
    }, hint: 'SettingsRepository.saveLanguage');
  }

  @override
  Future<Result<NotificationPrefs, Failure>> getNotificationPrefs() =>
      guardAsync(() async {
        final raw = await _local.getNotificationFlags();
        bool? on(String? v) => v == null ? null : v == '1';
        const defaults = NotificationPrefs();
        return NotificationPrefs(
          charges: on(raw.charges) ?? defaults.charges,
          events: on(raw.events) ?? defaults.events,
          claude: on(raw.claude) ?? defaults.claude,
        );
      }, hint: 'SettingsRepository.getNotificationPrefs');

  @override
  Future<Result<Unit, Failure>> saveNotificationPrefs(
    NotificationPrefs prefs,
  ) => guardAsync(() async {
    await _local.saveNotificationFlags(
      charges: prefs.charges ? '1' : '0',
      events: prefs.events ? '1' : '0',
      claude: prefs.claude ? '1' : '0',
    );
    return unit;
  }, hint: 'SettingsRepository.saveNotificationPrefs');
}
