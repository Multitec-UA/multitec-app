import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, kReleaseMode, visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/app_config.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/database/openers/sembast_io_opener.dart';
import 'package:multitec_app/core/database/openers/sembast_web_opener.dart';
import 'package:multitec_app/core/database/sembast_database.dart';
import 'package:multitec_app/core/events/event_bus_adapter.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_cache.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/shared_preferences.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/repositories/demo_announcements_repository.dart';
import 'package:multitec_app/features/announcements/data/repositories/http_announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/mock_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/data/repositories/http_events_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/data/repositories/demo_junta_repository.dart';
import 'package:multitec_app/features/junta/data/repositories/http_junta_repository.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/links/data/repositories/http_links_repository.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:multitec_app/features/notifications/data/repositories/http_notifications_repository.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/schedule/data/datasources/schedule_local_datasource.dart';
import 'package:multitec_app/features/schedule/data/datasources/schedule_mock_datasource.dart';
import 'package:multitec_app/features/schedule/data/datasources/schedule_remote_datasource.dart';
import 'package:multitec_app/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:multitec_app/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:multitec_app/features/schedule/domain/usecases/get_joined_schedule_items_usecase.dart';
import 'package:multitec_app/features/schedule/domain/usecases/get_latest_schedule_items_usecase.dart';
import 'package:multitec_app/features/schedule/domain/usecases/get_schedule_items_bytype_usecase.dart';
import 'package:multitec_app/features/schedule/domain/usecases/is_joined_usecase.dart';
import 'package:multitec_app/features/schedule/domain/usecases/toggle_join_schedule_item_usecase.dart';
import 'package:multitec_app/features/schedule/presentation/cubits/joined/joined_schedules_cubit.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/data/repositories/http_services_repository.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/http_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/user/data/repositories/user_repository_impl.dart';
import 'package:multitec_app/features/user/domain/repositories/user_repository.dart';
import 'package:multitec_app/features/user/presentation/cubits/user_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final locator = GetIt.instance;

/// The sign out of this build. The IAP web build has no schedule feature and
/// no Firebase: building the schedule repository there threw before IAP's
/// sign-out page could open (R2-functional 1), so it is never resolved.
@visibleForTesting
SignOutUseCase buildSignOutUseCase(
  GetIt l, {
  bool webIap = Environment.webIap,
}) => SignOutUseCase(
  l<AuthRepository>(),
  webIap ? null : l<ScheduleRepository>(),
);

Future<void> serviceLocatorSetUp([AppConfig config = const AppConfig()]) async {
  // Release builds never mock a single source, whatever the entrypoint asked.
  // `MT_DEMO` is a whole-app mode and mocks every source on its own.
  final mocks = config.activeMocks(releaseMode: kReleaseMode);
  bool mocked(MockTarget target) =>
      Environment.demoMode || mocks.contains(target);

  locator.registerSingleton<AppConfig>(config);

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

  /// Network ///
  locator.registerSingletonAsync<MtApiCache>(
    () => MtApiCache.create(
      // Read on each request: answers are kept per member.
      member: () => locator<FirebaseAuthDataSource>().getCurrentUser()?.id,
    ),
  );

  /// Locale ///
  // One instance behind two types: the app writes the member's language,
  // the network layer only reads it.
  locator.registerLazySingleton<AppLocaleProvider>(AppLocaleProvider.new);
  locator.registerLazySingleton<LocaleProvider>(locator.get<AppLocaleProvider>);

  /// EventBus ///
  locator.registerLazySingleton<EventBus>(EventBusImpl.new);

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
        : mocked(MockTarget.auth)
        ? MockAuthDataSource()
        : FirebaseAuthDataSource(),
  );

  // Repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(locator<FirebaseAuthDataSource>()),
  );

  // Services
  locator.registerLazySingleton<AuthService>(
    () => AuthService(
      locator<FirebaseAuthDataSource>(),
      // No answer kept for one member may be served to the next one. Waits
      // for the cache when the session ends before it is ready.
      onSignedOut: () async => (await locator.getAsync<MtApiCache>()).clear(),
    ),
  );

  // UseCases
  locator.registerFactory(
    () => SignInWithGoogleUseCase(locator<AuthRepository>()),
  );
  locator.registerFactory(() => buildSignOutUseCase(locator));

  /// User Feature ///
  // Repository
  locator.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(locator<FirebaseAuthDataSource>()),
  );

  // Cubits
  locator.registerLazySingleton<UserCubit>(
    () => UserCubit(locator<UserRepository>(), locator<AuthService>()),
  );

  /// Schedule Feature ///
  // Datasources
  locator.registerLazySingleton<ScheduleRemoteDataSource>(
    () => mocked(MockTarget.schedule)
        ? ScheduleMockDataSource()
        : ScheduleRemoteDataSource(),
  );
  locator.registerLazySingleton<ScheduleLocalDataSource>(
    () => ScheduleLocalDataSource(locator<LocalDatabase>()),
  );

  // Repository
  locator.registerLazySingleton<ScheduleRepository>(
    () => ScheduleRepositoryImpl(
      locator<ScheduleRemoteDataSource>(),
      locator<ScheduleLocalDataSource>(),
    ),
  );

  // UseCases
  locator.registerFactory<GetScheduleItemsByTypeUseCase>(
    () => GetScheduleItemsByTypeUseCase(locator<ScheduleRepository>()),
  );
  locator.registerFactory<GetLatestScheduleItemsUseCase>(
    () => GetLatestScheduleItemsUseCase(locator<ScheduleRepository>()),
  );
  locator.registerFactory<IsJoinedUseCase>(
    () => IsJoinedUseCase(
      locator<ScheduleRepository>(),
      locator<UserRepository>(),
    ),
  );
  locator.registerFactory<ToggleJoinScheduleItemUseCase>(
    () => ToggleJoinScheduleItemUseCase(
      locator<ScheduleRepository>(),
      locator<UserRepository>(),
      locator<EventBus>(),
    ),
  );
  locator.registerFactory<GetJoinedScheduleItemsUseCase>(
    () => GetJoinedScheduleItemsUseCase(
      locator<ScheduleRepository>(),
      locator<UserRepository>(),
    ),
  );
  locator.registerFactory(
    () => JoinedSchedulesCubit(
      locator<GetJoinedScheduleItemsUseCase>(),
      locator<EventBus>(),
    ),
  );

  /// Clock ///
  locator.registerLazySingleton<Clock>(() => DateTime.now);

  /// Subscriptions Feature ///
  // Demo data is the default; `--dart-define MT_API_BASE_URL=...` switches to
  // the real mt-app-api.
  locator.registerLazySingleton<DemoScenarioStore>(
    () => DemoScenarioStore(storage: locator<LocalStorageService>()),
  );
  // What the server can do for real; the demo can do everything.
  locator.registerLazySingleton<ServerFeatures>(
    () => Environment.hasMtApi ? ServerFeatures.none() : ServerFeatures.all(),
  );
  locator.registerLazySingleton<MtApiClient>(
    () => MtApiClient(
      // Read on each request, so the service is resolved only when a
      // call needs a token (never behind IAP).
      tokenProvider: ({forceRefresh = false}) =>
          locator<AuthService>().freshToken(forceRefresh: forceRefresh),
      localeProvider: locator<LocaleProvider>(),
      cache: locator<MtApiCache>().interceptor,
    ),
  );
  if (Environment.hasMtApi) {
    locator.registerLazySingleton<SubscriptionsRepository>(
      () => HttpSubscriptionsRepository(
        locator<MtApiClient>(),
        locator<Clock>(),
        features: locator<ServerFeatures>(),
        // Money and seats are never answered from the device.
        readOptions: locator<MtApiCache>().networkOnly,
        // The phone shows its own Google photo (Firebase `photoURL`); the web
        // build uses the server's same-origin copy (S-10).
        devicePhoto: kIsWeb || Environment.webIap
            ? null
            : () => FirebaseAuth.instance.currentUser?.photoURL,
      ),
    );
  } else {
    locator.registerLazySingleton<SubscriptionsRepository>(
      () => DemoSubscriptionsRepository(
        locator<DemoScenarioStore>(),
        locator<Clock>(),
      ),
    );
  }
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

  /// Events, announcements, links, services and board ///
  // The member API when there is one; demo data otherwise. The production
  // build never registers a demo repository.
  if (Environment.hasMtApi) {
    locator
      ..registerLazySingleton<EventsRepository>(
        () => HttpEventsRepository(locator<MtApiClient>()),
      )
      ..registerLazySingleton<AnnouncementsRepository>(
        () => HttpAnnouncementsRepository(locator<MtApiClient>()),
      )
      ..registerLazySingleton<LinksRepository>(
        () => HttpLinksRepository(locator<MtApiClient>()),
      )
      ..registerLazySingleton<ServicesRepository>(
        () => HttpServicesRepository(locator<MtApiClient>()),
      )
      ..registerLazySingleton<NotificationsRepository>(
        () => HttpNotificationsRepository(locator<MtApiClient>()),
      )
      ..registerLazySingleton<JuntaRepository>(
        () => HttpJuntaRepository(locator<MtApiClient>()),
      );
  } else {
    locator
      ..registerLazySingleton<EventsRepository>(
        () => DemoEventsRepository(locator<Clock>()),
      )
      ..registerLazySingleton<AnnouncementsRepository>(
        () => DemoAnnouncementsRepository(locator<Clock>()),
      )
      ..registerLazySingleton<LinksRepository>(DemoLinksRepository.new)
      ..registerLazySingleton<ServicesRepository>(
        () => DemoServicesRepository(locator<Clock>()),
      )
      ..registerLazySingleton<NotificationsRepository>(
        () => DemoNotificationsRepository(
          locator<Clock>(),
          locator<EventsRepository>(),
          locator<AnnouncementsRepository>(),
        ),
      )
      ..registerLazySingleton<JuntaRepository>(DemoJuntaRepository.new);
  }

  /// Tabs and detail screens ///
  locator.registerFactory(
    () => AgendaCubit(locator<EventsRepository>(), locator<Clock>()),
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
