import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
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
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/single_child_widget.dart';

import 'demo_repositories.dart';
import 'demo_subscriptions.dart';

export 'demo_repositories.dart';
export 'demo_subscriptions.dart';

/// "Today" of every widget test: 28 Nov 2026.
final DateTime testNow = DateTime(2026, 11, 28, 10);
DateTime testClock() => testNow;

/// The Avisos inbox on [repo], wired through its use cases.
NotificationsCubit notificationsCubitOn(
  NotificationsRepository repo, [
  Clock clock = testClock,
]) => NotificationsCubit(
  getNotifications: GetNotificationsUseCase(repo),
  markAllRead: MarkAllNotificationsReadUseCase(repo),
  clock: clock,
);

/// The Agenda on [repo], wired through its use cases.
AgendaCubit agendaCubitOn(EventsRepository repo, [Clock clock = testClock]) =>
    AgendaCubit(
      getEvents: GetEventsUseCase(repo),
      setAttending: SetAttendingUseCase(repo),
      clock: clock,
    );

/// The board tab on [junta] and [links], wired through its use cases.
JuntaCubit juntaCubitOn(
  JuntaRepository junta,
  LinksRepository links, [
  Clock clock = testClock,
]) => JuntaCubit(
  getSummary: GetJuntaSummaryUseCase(junta),
  getApprovals: GetPendingApprovalsUseCase(junta),
  getHealth: GetServiceHealthUseCase(junta),
  getLinks: GetLinksUseCase(links),
  decide: DecideApprovalUseCase(junta),
  clock: clock,
);

/// Demo notices built on the demo events and announcements.
NotificationsCubit demoNotificationsCubit() =>
    notificationsCubitOn(DemoNotificationsRepo(testClock));

/// Demo events, as the Agenda tab and the home's next event read them.
AgendaCubit demoAgendaCubit() => agendaCubitOn(DemoEventsRepo(testClock));

/// Demo club notices, as the home's latest notice reads them.
AnnouncementsCubit demoAnnouncementsCubit() => AnnouncementsCubit(
  GetAnnouncementsUseCase(DemoAnnouncementsRepo(testClock)),
);

/// The Claude account actions on [repo], as the /seat routes provide them.
ClaudeAccountsCubit claudeAccountsCubit(SubscriptionsRepository repo) {
  final cubit = ClaudeAccountsCubit(
    add: AddClaudeAccountUseCase(repo),
    cancel: CancelClaudeAccountUseCase(repo),
    resume: ResumeClaudeAccountUseCase(repo),
    portal: OpenClaudeAccountPortalUseCase(repo),
    waitlist: JoinClaudeWaitlistUseCase(repo),
  );
  addTearDown(cubit.close);
  return cubit;
}

/// The Minecraft page on [repo], wired through its use cases.
MinecraftCubit minecraftCubitOn(
  ServicesRepository repo, [
  Clock clock = testClock,
]) => MinecraftCubit(
  getStatus: GetMinecraftStatusUseCase(repo),
  allowIp: AllowMinecraftIpUseCase(repo),
  removeIp: RemoveMinecraftIpUseCase(repo),
  clock: clock,
);

/// The Servicios tab on [services] and [links], wired through its use cases.
ServicesCubit servicesCubitOn(
  ServicesRepository services,
  LinksRepository links, {
  Clock clock = testClock,
  bool cloud = Environment.cloudEnabled,
}) => ServicesCubit(
  getMinecraftStatus: GetMinecraftStatusUseCase(services),
  getCloudApps: GetCloudAppsUseCase(services),
  getHighlights: GetServiceHighlightsUseCase(services),
  getLinks: GetLinksUseCase(links),
  clock: clock,
  cloud: cloud,
);

/// The notification switches of Yo saved in [storage] (a fresh in-memory
/// one by default), through the real settings repository.
NotificationPrefsCubit notificationPrefsCubitOn([
  LocalStorageService? storage,
]) {
  final repo = SettingsRepositoryImpl(
    SettingsLocalDataSource(storage ?? MemoryStorage()),
  );
  return NotificationPrefsCubit(
    getPrefs: GetNotificationPrefsUseCase(repo),
    savePrefs: SaveNotificationPrefsUseCase(repo),
  );
}

/// The app's theme, read from and saved to [settings].
ThemeCubit themeCubitOn(SettingsRepository settings) => ThemeCubit(
  getThemeMode: GetThemeModeUseCase(settings),
  saveThemeMode: SaveThemeModeUseCase(settings),
);

/// The app's language, read from and saved to [settings].
LocaleCubit localeCubitOn(SettingsRepository settings) => LocaleCubit(
  getLanguage: GetLanguageUseCase(settings),
  saveLanguage: SaveLanguageUseCase(settings),
);

/// In-memory device storage.
class MemoryStorage implements LocalStorageService {
  final Map<String, String> data = {};

  @override
  Future<String?> getData(String key) async => data[key];

  @override
  Future<void> removeData(String key) async => data.remove(key);

  @override
  Future<void> saveData(String key, String value) async => data[key] = value;
}

class FakeSettingsRepository implements SettingsRepository {
  ThemeMode mode = ThemeMode.system;
  Locale? locale;

  @override
  Future<Result<LanguagePreference?, Failure>> getLanguage() async {
    final l = locale;
    return Success(
      l == null ? null : LanguagePreference(l.languageCode, l.countryCode),
    );
  }

  @override
  LanguagePreference? get currentLanguage {
    final l = locale;
    return l == null ? null : LanguagePreference(l.languageCode, l.countryCode);
  }

  @override
  Future<Result<ThemePreference, Failure>> getThemeMode() async =>
      Success(ThemePreference.values.byName(mode.name));

  @override
  Future<Result<Unit, Failure>> saveLanguage(LanguagePreference? l) async {
    locale = l == null ? null : Locale(l.languageCode, l.countryCode);
    return const Success(unit);
  }

  @override
  Future<Result<Unit, Failure>> saveThemeMode(ThemePreference m) async {
    mode = ThemeMode.values.byName(m.name);
    return const Success(unit);
  }

  NotificationPrefs prefs = const NotificationPrefs();

  @override
  Future<Result<NotificationPrefs, Failure>> getNotificationPrefs() async =>
      Success(prefs);

  @override
  Future<Result<Unit, Failure>> saveNotificationPrefs(
    NotificationPrefs p,
  ) async {
    prefs = p;
    return const Success(unit);
  }
}

/// Everything the subscription screens need, built on the demo repository.
class TestKit {
  TestKit(DemoScenario scenario) {
    store = DemoScenarioStore(initial: scenario);
    repo = DemoSubscriptionsRepo(store, testClock);
    subscriptions = SubscriptionsCubit(
      getProfile: GetProfileUseCase(repo),
      getMembership: GetMembershipUseCase(repo),
      getClaudeAccounts: GetClaudeAccountsUseCase(repo),
      clock: testClock,
    );
  }

  late final DemoScenarioStore store;
  late final DemoSubscriptionsRepo repo;
  late final SubscriptionsCubit subscriptions;

  RenewalCubit renewal() =>
      RenewalCubit(QuoteRenewalUseCase(repo), StartRenewalUseCase(repo));

  ClaudeAccountsCubit claudeAccounts() => claudeAccountsCubit(repo);

  CancellationCubit cancellation() => CancellationCubit(
    PreviewCancellationUseCase(repo),
    CancelMembershipUseCase(repo),
    ResumeMembershipUseCase(repo),
  );

  Future<void> dispose() async {
    await subscriptions.close();
    repo.dispose();
  }
}

/// The kit's subscriptions cubit as a provider for the screen under test.
BlocProvider<SubscriptionsCubit> subscriptionsProvider(TestKit kit) =>
    BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions);

/// A member's subscriptions cubit, already loaded, for screens that read the
/// caller's role.
Future<SubscriptionsCubit> memberSubscriptions() async {
  final kit = TestKit(DemoScenario.active);
  addTearDown(kit.dispose);
  await kit.subscriptions.load();
  return kit.subscriptions;
}

extension PumpMt on WidgetTester {
  /// Scrolls the page (the first scrollable) until [finder] is on screen.
  Future<void> scrollTo(Finder finder) async {
    await scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await pump();
  }

  /// Phone-sized surface (390x844) so layouts match the mockups.
  void usePhoneSurface() {
    view.physicalSize = const Size(390 * 3, 844 * 3);
    view.devicePixelRatio = 3;
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  }

  /// Theme, l10n (Spanish by default) and the given providers around [child].
  Future<void> pumpMt(
    Widget child, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('es'),
    List<SingleChildWidget> providers = const [],
  }) async {
    usePhoneSurface();
    final home = providers.isEmpty
        ? child
        : MultiBlocProvider(providers: providers, child: child);
    await pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: themeLight,
        darkTheme: themeDark,
        themeMode: brightness == Brightness.light
            ? ThemeMode.light
            : ThemeMode.dark,
        home: home,
      ),
    );
    await pump();
  }
}
