import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  late MemoryStorage storage;
  late SettingsRepositoryImpl repo;

  setUp(() {
    storage = MemoryStorage();
    repo = SettingsRepositoryImpl(SettingsLocalDataSource(storage));
  });

  test('theme: saved by name, unknown or missing reads as system', () async {
    expect(await repo.getThemeMode(), ThemePreference.system);
    await repo.saveThemeMode(ThemePreference.dark);
    expect(storage.data[LocalStorageKeys.themeMode], 'dark');
    expect(await repo.getThemeMode(), ThemePreference.dark);
    storage.data[LocalStorageKeys.themeMode] = 'sepia';
    expect(await repo.getThemeMode(), ThemePreference.system);
  });

  test('language: saved as `en` or `es_ES`, null removes it', () async {
    expect(await repo.getLanguage(), isNull);

    await repo.saveLanguage(const LanguagePreference('en'));
    expect(storage.data[LocalStorageKeys.locale], 'en');
    expect(await repo.getLanguage(), const LanguagePreference('en'));

    await repo.saveLanguage(const LanguagePreference('es', 'ES'));
    expect(storage.data[LocalStorageKeys.locale], 'es_ES');
    expect(await repo.getLanguage(), const LanguagePreference('es', 'ES'));

    await repo.saveLanguage(null);
    expect(storage.data.containsKey(LocalStorageKeys.locale), isFalse);
    expect(await repo.getLanguage(), isNull);
  });
}
