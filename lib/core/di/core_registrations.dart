import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/database/openers/sembast_io_opener.dart';
import 'package:multitec_app/core/database/openers/sembast_web_opener.dart';
import 'package:multitec_app/core/database/sembast_database.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_cache.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/shared_preferences.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences, the local database and the member API cache.
void registerStorage(GetIt locator) {
  /// Preferences ///
  locator.registerSingletonAsync<SharedPreferences>(
    SharedPreferences.getInstance,
  );
  locator.registerSingletonAsync<LocalStorageService>(
    () async => SharedPreferencesService(
      preferences: await locator.getAsync<SharedPreferences>(),
    ),
  );

  /// Local database ///
  if (kIsWeb) {
    locator.registerLazySingleton<LocalDatabase>(
      () => SembastDatabase(opener: SembastWebOpener()),
    );
  } else {
    locator.registerLazySingleton<LocalDatabase>(
      () => SembastDatabase(opener: SembastIoOpener()),
    );
  }

  /// Member API cache ///
  // What the app shows when the member API cannot be reached. Answers are
  // kept per member: the key holds the signed-in member, read on each request.
  locator.registerSingletonAsync<MtApiCache>(
    () => MtApiCache.create(
      member: () => locator<AuthRemoteDataSource>().currentUser()?.id,
    ),
  );
}

/// The app's clock.
void registerClock(GetIt locator) {
  /// Clock ///
  locator.registerLazySingleton<Clock>(() => DateTime.now);
}

/// The language the member API answers in: the one the member chose in the
/// app, Spanish until then. Read on every request, so a switch applies to the
/// next call.
@visibleForTesting
String apiLanguageCode(SettingsRepository settings) =>
    settings.currentLanguage?.languageCode ?? 'es';

/// What the server can do, and the member API client every remote
/// datasource uses.
void registerMemberApi(GetIt locator) {
  // What the server can do for real; the demo can do everything.
  locator.registerLazySingleton<ServerFeatures>(
    () => Environment.hasMtApi ? ServerFeatures.none() : ServerFeatures.all(),
  );
  locator.registerLazySingleton<MtApiClient>(
    () => MtApiClient(
      tokens: locator<AuthService>(),
      languageCode: () => apiLanguageCode(locator<SettingsRepository>()),
      baseUrl: Environment.apiBaseUrl,
      webIap: Environment.webIap,
      cache: locator<MtApiCache>().interceptor,
    ),
  );
}
