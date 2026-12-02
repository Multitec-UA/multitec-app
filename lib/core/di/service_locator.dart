import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/database/openers/sembast_io_opener.dart';
import 'package:multitec_app/core/database/openers/sembast_web_opener.dart';
import 'package:multitec_app/core/database/sembast_database.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/shared_preferences.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/mock_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:multitec_app/features/auth/data/repositories/device_data_repository_impl.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/user/data/repositories/user_repository_impl.dart';
import 'package:multitec_app/features/user/domain/repositories/user_repository.dart';
import 'package:multitec_app/features/user/presentation/cubits/user_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final locator = GetIt.instance;
const useMocks = false;

/// The sign out of this build. The IAP web build keeps nothing on the device
/// and has no local database to open before IAP's sign-out page
/// (R2-functional 1), so it clears nothing.
@visibleForTesting
SignOutUseCase buildSignOutUseCase(
  GetIt l, {
  bool webIap = Environment.webIap,
}) => SignOutUseCase(
  l<AuthRepository>(),
  webIap ? null : l<DeviceDataRepository>(),
);

Future<void> serviceLocatorSetUp() async {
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

  /// App Settings ///
  /// DataSource
  locator.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(locator<LocalStorageService>()),
  );

  // Repository
  locator.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(locator<SettingsLocalDataSource>()),
  );

  // Cubit
  locator.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(locator<SettingsRepository>()),
  );
  locator.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(locator<SettingsRepository>()),
  );

  /// Auth Feature ///
  // Datasources
  locator.registerLazySingleton<FirebaseAuthDataSource>(
    () => Environment.webIap
        ? IapAuthDataSource()
        : useMocks || Environment.demoMode
        ? MockAuthDataSource()
        : FirebaseAuthDataSource(),
  );

  // Repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(locator<FirebaseAuthDataSource>()),
  );

  // Services
  locator.registerLazySingleton<AuthService>(
    () => AuthService(locator<AuthRepository>()),
  );

  // UseCases
  locator.registerFactory(
    () => SignInWithGoogleUseCase(locator<AuthRepository>()),
  );
  locator.registerFactory(() => buildSignOutUseCase(locator));

  // Cubits
  locator.registerFactory(
    () => SignInCubit(locator<SignInWithGoogleUseCase>()),
  );

  /// User Feature ///
  // Repository
  locator.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(locator<FirebaseAuthDataSource>()),
  );

  // Cubits
  locator.registerLazySingleton<UserCubit>(
    () => UserCubit(locator<UserRepository>(), locator<AuthService>()),
  );

  /// Device data ///
  locator.registerLazySingleton<DeviceDataRepository>(
    () => DeviceDataRepositoryImpl(locator<LocalDatabase>()),
  );

  /// Clock ///
  locator.registerLazySingleton<Clock>(() => DateTime.now);

  /// Subscriptions Feature ///
  // Demo data is the default; `--dart-define MT_API_BASE_URL=...` switches to
  // the real mt-app-api.
  locator
    ..registerLazySingleton<DemoScenarioStore>(
      () => DemoScenarioStore(storage: locator<LocalStorageService>()),
    )
    // The same store, as the domain sees it (the demo switch sheet).
    ..registerLazySingleton<DemoScenarioRepository>(
      locator.get<DemoScenarioStore>,
    );
  // What the server can do for real; the demo can do everything.
  locator.registerLazySingleton<ServerFeatures>(
    () => Environment.hasMtApi ? ServerFeatures.none() : ServerFeatures.all(),
  );
  locator.registerLazySingleton<MtApiClient>(
    () => MtApiClient(
      authService: locator<AuthService>(),
      // The language the member chose; Spanish until then.
      languageCode: () => locator<LocaleCubit>().state?.languageCode ?? 'es',
    ),
  );
  // Datasources: the real mt-app-api, or the demo scenarios without it.
  locator.registerLazySingleton<SubscriptionsRemoteDataSource>(
    () => Environment.hasMtApi
        ? SubscriptionsRemoteDataSource(
            locator<MtApiClient>(),
            locator<Clock>(),
            features: locator<ServerFeatures>(),
          )
        : SubscriptionsMockDataSource(
            locator<DemoScenarioStore>(),
            locator<Clock>(),
          ),
  );

  // Repository
  locator.registerLazySingleton<SubscriptionsRepository>(
    () => SubscriptionsRepositoryImpl(
      locator<SubscriptionsRemoteDataSource>(),
      locator<Clock>(),
      // The phone shows its own Google photo (Firebase `photoURL`); the web
      // build uses the server's same-origin copy (S-10), and the demo its
      // own picture.
      devicePhoto: !Environment.hasMtApi || kIsWeb || Environment.webIap
          ? null
          : () => FirebaseAuth.instance.currentUser?.photoURL,
    ),
  );
  locator.registerFactory(
    () => GetProfileUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetClaudeAccountsUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => QuoteRenewalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => StartRenewalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => OpenBillingPortalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => PreviewCancellationUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => CancelMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetJoinUrlUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => ResumeMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => JoinClaudeWaitlistUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => AddClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => CancelClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => ResumeClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => OpenClaudeAccountPortalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => SubscriptionsCubit(
      getProfile: locator<GetProfileUseCase>(),
      getMembership: locator<GetMembershipUseCase>(),
      getClaudeAccounts: locator<GetClaudeAccountsUseCase>(),
      clock: locator<Clock>(),
    ),
  );
  locator.registerFactory(
    () => RenewalCubit(
      locator<QuoteRenewalUseCase>(),
      locator<StartRenewalUseCase>(),
    ),
  );
  locator.registerFactory(
    () => CancellationCubit(
      locator<PreviewCancellationUseCase>(),
      locator<CancelMembershipUseCase>(),
      locator<ResumeMembershipUseCase>(),
    ),
  );
  locator.registerFactory(
    () => ClaudeAccountsCubit(
      add: locator<AddClaudeAccountUseCase>(),
      cancel: locator<CancelClaudeAccountUseCase>(),
      resume: locator<ResumeClaudeAccountUseCase>(),
      portal: locator<OpenClaudeAccountPortalUseCase>(),
      waitlist: locator<JoinClaudeWaitlistUseCase>(),
    ),
  );
  locator.registerFactory(
    () => MembershipActionsCubit(
      billingPortal: locator<OpenBillingPortalUseCase>(),
      joinUrl: locator<GetJoinUrlUseCase>(),
    ),
  );

  /// Events, announcements, links, services and board ///
  // Datasources: the member API when there is one; demo data otherwise. The
  // production build never registers a demo datasource.
  if (Environment.hasMtApi) {
    locator
      ..registerLazySingleton<EventsRemoteDataSource>(
        () => EventsRemoteDataSource(locator<MtApiClient>()),
      )
      ..registerLazySingleton<AnnouncementsRemoteDataSource>(
        () => AnnouncementsRemoteDataSource(locator<MtApiClient>()),
      )
      ..registerLazySingleton<LinksRemoteDataSource>(
        () => LinksRemoteDataSource(locator<MtApiClient>()),
      )
      ..registerLazySingleton<ServicesRemoteDataSource>(
        () => ServicesRemoteDataSource(locator<MtApiClient>()),
      )
      ..registerLazySingleton<NotificationsRemoteDataSource>(
        () => NotificationsRemoteDataSource(locator<MtApiClient>()),
      )
      ..registerLazySingleton<JuntaRemoteDataSource>(
        () => JuntaRemoteDataSource(locator<MtApiClient>()),
      );
  } else {
    locator
      ..registerLazySingleton<EventsRemoteDataSource>(
        () => EventsMockDataSource(locator<Clock>()),
      )
      ..registerLazySingleton<AnnouncementsRemoteDataSource>(
        () => AnnouncementsMockDataSource(locator<Clock>()),
      )
      ..registerLazySingleton<LinksRemoteDataSource>(LinksMockDataSource.new)
      ..registerLazySingleton<ServicesRemoteDataSource>(
        () => ServicesMockDataSource(locator<Clock>()),
      )
      ..registerLazySingleton<NotificationsRemoteDataSource>(
        () => NotificationsMockDataSource(
          locator<Clock>(),
          locator<EventsRemoteDataSource>(),
          locator<AnnouncementsRemoteDataSource>(),
        ),
      )
      ..registerLazySingleton<JuntaRemoteDataSource>(JuntaMockDataSource.new);
  }
  // Repositories
  locator
    ..registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(
        locator<EventsRemoteDataSource>(),
        // Relative image addresses are served by the member API itself.
        apiBase: Environment.hasMtApi
            ? Uri.parse(Environment.apiBaseUrl)
            : null,
      ),
    )
    ..registerLazySingleton<AnnouncementsRepository>(
      () =>
          AnnouncementsRepositoryImpl(locator<AnnouncementsRemoteDataSource>()),
    )
    ..registerLazySingleton<LinksRepository>(
      () => LinksRepositoryImpl(locator<LinksRemoteDataSource>()),
    )
    ..registerLazySingleton<ServicesRepository>(
      () => ServicesRepositoryImpl(locator<ServicesRemoteDataSource>()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () =>
          NotificationsRepositoryImpl(locator<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton<JuntaRepository>(
      () => JuntaRepositoryImpl(locator<JuntaRemoteDataSource>()),
    );

  /// Tabs and detail screens ///
  locator.registerFactory(
    () => AgendaCubit(locator<EventsRepository>(), locator<Clock>()),
  );
  locator
    ..registerFactory(
      () => GetAnnouncementsUseCase(locator<AnnouncementsRepository>()),
    )
    ..registerFactory(
      () => AnnouncementsCubit(locator<GetAnnouncementsUseCase>()),
    );
  locator.registerFactory(
    () => ServicesCubit(
      services: locator<ServicesRepository>(),
      links: locator<LinksRepository>(),
      clock: locator<Clock>(),
      storage: locator<LocalStorageService>(),
    ),
  );
  locator.registerFactory(
    () => MinecraftCubit(locator<ServicesRepository>(), locator<Clock>()),
  );
  locator.registerFactory(
    () => JuntaCubit(
      locator<JuntaRepository>(),
      locator<LinksRepository>(),
      locator<Clock>(),
    ),
  );
  locator.registerFactory(
    () => NotificationsCubit(
      locator<NotificationsRepository>(),
      locator<Clock>(),
    ),
  );
  locator.registerFactory(
    () => NotificationPrefsCubit(locator<LocalStorageService>()),
  );

  await locator.allReady();
}

void serviceLocatorDispose() {
  locator.reset();
}
