import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';

/// App settings: datasource, repository and the app-wide theme and
/// language cubits.
void registerSettings(GetIt locator) {
  /// App Settings ///
  /// DataSource
  locator.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(locator<LocalStorageService>()),
  );

  // Repository
  locator.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(locator<SettingsLocalDataSource>()),
  );

  // Cubits: one for the whole app, read once when first used.
  locator.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(
      getThemeMode: locator<GetThemeModeUseCase>(),
      saveThemeMode: locator<SaveThemeModeUseCase>(),
    )..init(),
  );
  locator.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(
      getLanguage: locator<GetLanguageUseCase>(),
      saveLanguage: locator<SaveLanguageUseCase>(),
    )..init(),
  );
}

/// The settings use cases and the notification preferences cubit.
void registerSettingsUseCases(GetIt locator) {
  locator
    ..registerFactory(() => GetThemeModeUseCase(locator<SettingsRepository>()))
    ..registerFactory(() => SaveThemeModeUseCase(locator<SettingsRepository>()))
    ..registerFactory(() => GetLanguageUseCase(locator<SettingsRepository>()))
    ..registerFactory(() => SaveLanguageUseCase(locator<SettingsRepository>()))
    ..registerFactory(
      () => GetNotificationPrefsUseCase(locator<SettingsRepository>()),
    )
    ..registerFactory(
      () => SaveNotificationPrefsUseCase(locator<SettingsRepository>()),
    )
    ..registerFactory(
      () => NotificationPrefsCubit(
        getPrefs: locator<GetNotificationPrefsUseCase>(),
        savePrefs: locator<SaveNotificationPrefsUseCase>(),
      ),
    );
}
