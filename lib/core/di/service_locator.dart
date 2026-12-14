import 'package:flutter/foundation.dart'
    show kIsWeb, kReleaseMode, visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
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
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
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
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/domain/usecases/allow_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_cloud_apps_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_service_highlights_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/remove_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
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
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

final locator = GetIt.instance;

/// The language the member API answers in: the one the member chose in the
/// app, Spanish until then. Read on every request, so a switch applies to the
/// next call.
@visibleForTesting
String apiLanguageCode(SettingsRepository settings) =>
    settings.currentLanguage?.languageCode ?? 'es';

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

/// The areas this build backs with demo data (see [resolveMockAreas]).
/// Release builds never honour `MT_MOCKS`, so a partial mock can never ship.
@visibleForTesting
Set<MockArea> buildMockAreas({
  bool release = kReleaseMode,
  bool webIap = Environment.webIap,
  bool demo = Environment.demoMode,
  bool? hasApi,
  String requested = requestedMockAreas,
}) => resolveMockAreas(
  release: release,
  webIap: webIap,
  demo: demo,
  hasApi: hasApi ?? Environment.hasMtApi,
  requested: requested,
);

/// Events, announcements, links, services, notifications and the board:
/// each area's datasource is its demo version when [mocks] names it, the
/// member API otherwise.
@visibleForTesting
void registerContentDataSources(GetIt l, Set<MockArea> mocks) {
  bool mocked(MockArea a) => mocks.contains(a);
  l
    ..registerLazySingleton<EventsRemoteDataSource>(
      () => mocked(MockArea.events)
          ? EventsMockDataSource(l<Clock>())
          : EventsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => mocked(MockArea.announcements)
          ? AnnouncementsMockDataSource(l<Clock>())
          : AnnouncementsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<LinksRemoteDataSource>(
      () => mocked(MockArea.links)
          ? LinksMockDataSource()
          : LinksRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<ServicesRemoteDataSource>(
      () => mocked(MockArea.services)
          ? ServicesMockDataSource(l<Clock>())
          : ServicesRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => mocked(MockArea.notifications)
          // Demo notices come from demo events and announcements: the shared
          // ones when those areas are mocked too, their own otherwise.
          ? _demoNotifications(
              l<Clock>(),
              mocked(MockArea.events)
                  ? l<EventsRemoteDataSource>()
                  : EventsMockDataSource(l<Clock>()),
              mocked(MockArea.announcements)
                  ? l<AnnouncementsRemoteDataSource>()
                  : AnnouncementsMockDataSource(l<Clock>()),
            )
          : NotificationsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<JuntaRemoteDataSource>(
      () => mocked(MockArea.junta)
          ? JuntaMockDataSource()
          : JuntaRemoteDataSource(l<MtApiClient>()),
    );
}

/// The demo notices, fed with the domain events and announcements of
/// [events] and [announcements].
NotificationsMockDataSource _demoNotifications(
  Clock clock,
  EventsRemoteDataSource events,
  AnnouncementsRemoteDataSource announcements,
) => NotificationsMockDataSource(
  clock,
  events: () async => [for (final e in await events.getEvents()) e.toDomain()],
  announcements: () async => [
    for (final a in await announcements.getAnnouncements()) a.toDomain(),
  ],
);

Future<void> serviceLocatorSetUp() async {
  // Chosen once: which areas run on demo data in this build.
  final mocks = buildMockAreas();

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

  /// Auth Feature ///
  // Datasources
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => Environment.webIap
        ? IapAuthDataSource(
            signOutUrl: Uri.base.resolve(Environment.iapSignOutPath),
          )
        : mocks.contains(MockArea.auth)
        ? AuthMockDataSource()
        : AuthRemoteDataSource(),
  );

  // Repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(locator<AuthRemoteDataSource>()),
  );

  // Services
  locator.registerLazySingleton<AuthService>(
    () => AuthService(
      locator<AuthRepository>(),
      // No answer kept for one member may be served to the next one, whoever
      // ends the session. The IAP web build keeps nothing on the device.
      deviceData: Environment.webIap ? null : locator<DeviceDataRepository>(),
    ),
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

  /// Device data ///
  locator.registerLazySingleton<DeviceDataRepository>(
    () => DeviceDataRepositoryImpl(
      locator<LocalDatabase>(),
      // Waits for the cache when the session ends before it is ready.
      clearApiCache: () async => (await locator.getAsync<MtApiCache>()).clear(),
    ),
  );

  /// Clock ///
  locator.registerLazySingleton<Clock>(() => DateTime.now);

  /// Subscriptions Feature ///
  // Demo data when the area is mocked (`MT_DEMO`, no member API, or
  // `MT_MOCKS=subscriptions` in a development build).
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
      tokens: locator<AuthService>(),
      languageCode: () => apiLanguageCode(locator<SettingsRepository>()),
      baseUrl: Environment.apiBaseUrl,
      webIap: Environment.webIap,
      cache: locator<MtApiCache>().interceptor,
    ),
  );
  // Datasources: the real mt-app-api, or the demo scenarios without it.
  locator.registerLazySingleton<SubscriptionsRemoteDataSource>(
    () => !mocks.contains(MockArea.subscriptions)
        ? SubscriptionsRemoteDataSource(
            locator<MtApiClient>(),
            locator<Clock>(),
            features: locator<ServerFeatures>(),
            // Money and seats are never answered from the device.
            readOptions: locator<MtApiCache>().networkOnly,
          )
        : SubscriptionsMockDataSource(
            locator<DemoScenarioStore>(),
            locator<Clock>(),
            // Demo web build address options: `?claude=two`, `?photo=0`.
            claude: DemoClaude.fromName(Uri.base.queryParameters['claude']),
            showPhoto: Uri.base.queryParameters['photo'] != '0',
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
      devicePhoto:
          mocks.contains(MockArea.subscriptions) || kIsWeb || Environment.webIap
          ? null
          : () => locator<AuthRemoteDataSource>().devicePhoto(),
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
  // Datasources: the member API, or demo data for each mocked area. A
  // release build mocks only when it has no member API at all.
  registerContentDataSources(locator, mocks);
  // Repositories
  locator
    ..registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(
        locator<EventsRemoteDataSource>(),
        // Relative image addresses are served by the member API itself.
        apiBase: mocks.contains(MockArea.events)
            ? null
            : Uri.parse(Environment.apiBaseUrl),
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
  locator
    ..registerFactory(() => GetEventsUseCase(locator<EventsRepository>()))
    ..registerFactory(() => SetAttendingUseCase(locator<EventsRepository>()))
    ..registerFactory(
      () => AgendaCubit(
        getEvents: locator<GetEventsUseCase>(),
        setAttending: locator<SetAttendingUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(
      () => GetAnnouncementsUseCase(locator<AnnouncementsRepository>()),
    )
    ..registerFactory(
      () => AnnouncementsCubit(locator<GetAnnouncementsUseCase>()),
    );
  locator
    ..registerFactory(() => GetLinksUseCase(locator<LinksRepository>()))
    ..registerFactory(
      () => GetMinecraftStatusUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => AllowMinecraftIpUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => RemoveMinecraftIpUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(() => GetCloudAppsUseCase(locator<ServicesRepository>()))
    ..registerFactory(
      () => GetServiceHighlightsUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => ServicesCubit(
        getMinecraftStatus: locator<GetMinecraftStatusUseCase>(),
        getCloudApps: locator<GetCloudAppsUseCase>(),
        getHighlights: locator<GetServiceHighlightsUseCase>(),
        getLinks: locator<GetLinksUseCase>(),
        clock: locator<Clock>(),
        cloud: Environment.cloudEnabled,
      ),
    )
    ..registerFactory(
      () => MinecraftCubit(
        getStatus: locator<GetMinecraftStatusUseCase>(),
        allowIp: locator<AllowMinecraftIpUseCase>(),
        removeIp: locator<RemoveMinecraftIpUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(() => GetJuntaSummaryUseCase(locator<JuntaRepository>()))
    ..registerFactory(
      () => GetPendingApprovalsUseCase(locator<JuntaRepository>()),
    )
    ..registerFactory(() => GetServiceHealthUseCase(locator<JuntaRepository>()))
    ..registerFactory(() => DecideApprovalUseCase(locator<JuntaRepository>()))
    ..registerFactory(
      () => JuntaCubit(
        getSummary: locator<GetJuntaSummaryUseCase>(),
        getApprovals: locator<GetPendingApprovalsUseCase>(),
        getHealth: locator<GetServiceHealthUseCase>(),
        getLinks: locator<GetLinksUseCase>(),
        decide: locator<DecideApprovalUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(
      () => GetNotificationsUseCase(locator<NotificationsRepository>()),
    )
    ..registerFactory(
      () => MarkAllNotificationsReadUseCase(locator<NotificationsRepository>()),
    )
    ..registerFactory(
      () => NotificationsCubit(
        getNotifications: locator<GetNotificationsUseCase>(),
        markAllRead: locator<MarkAllNotificationsReadUseCase>(),
        clock: locator<Clock>(),
      ),
    );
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

  await locator.allReady();
}
