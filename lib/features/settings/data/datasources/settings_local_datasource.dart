import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._storage);

  final LocalStorageService _storage;

  Future<void> saveThemeMode(String raw) =>
      _storage.saveData(LocalStorageKeys.themeMode, raw);

  Future<String?> getThemeMode() =>
      _storage.getData(LocalStorageKeys.themeMode);

  Future<void> saveLocale(String? locale) async {
    if (locale == null || locale.isEmpty) {
      await _storage.removeData(LocalStorageKeys.locale);
    } else {
      await _storage.saveData(LocalStorageKeys.locale, locale);
    }
  }

  Future<String?> getLocale() => _storage.getData(LocalStorageKeys.locale);

  /// The raw `1`/`0` value of each notification switch, null when unsaved.
  Future<({String? charges, String? events, String? claude})>
  getNotificationFlags() async => (
    charges: await _storage.getData(LocalStorageKeys.notifyCharges),
    events: await _storage.getData(LocalStorageKeys.notifyEvents),
    claude: await _storage.getData(LocalStorageKeys.notifyClaude),
  );

  Future<void> saveNotificationFlags({
    required String charges,
    required String events,
    required String claude,
  }) async {
    await _storage.saveData(LocalStorageKeys.notifyCharges, charges);
    await _storage.saveData(LocalStorageKeys.notifyEvents, events);
    await _storage.saveData(LocalStorageKeys.notifyClaude, claude);
  }
}
