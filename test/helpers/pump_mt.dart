import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/announcements/data/repositories/demo_announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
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

/// "Today" of every widget test: 28 Nov 2026.
final DateTime testNow = DateTime(2026, 11, 28, 10);
DateTime testClock() => testNow;

/// Demo notices built on the demo events and announcements.
NotificationsCubit demoNotificationsCubit() => NotificationsCubit(
  DemoNotificationsRepository(
    testClock,
    DemoEventsRepository(testClock),
    DemoAnnouncementsRepository(testClock),
  ),
  testClock,
);

/// Demo events, as the Agenda tab and the home's next event read them.
AgendaCubit demoAgendaCubit() =>
    AgendaCubit(DemoEventsRepository(testClock), testClock);

/// Demo club notices, as the home's latest notice reads them.
AnnouncementsCubit demoAnnouncementsCubit() => AnnouncementsCubit(
  GetAnnouncementsUseCase(DemoAnnouncementsRepository(testClock)),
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
  Future<LanguagePreference?> getLanguage() async {
    final l = locale;
    return l == null ? null : LanguagePreference(l.languageCode, l.countryCode);
  }

  @override
  Future<ThemePreference> getThemeMode() async =>
      ThemePreference.values.byName(mode.name);

  @override
  Future<void> saveLanguage(LanguagePreference? l) async =>
      locale = l == null ? null : Locale(l.languageCode, l.countryCode);

  @override
  Future<void> saveThemeMode(ThemePreference m) async =>
      mode = ThemeMode.values.byName(m.name);
}

/// Everything the subscription screens need, built on the demo repository.
class TestKit {
  TestKit(DemoScenario scenario) {
    store = DemoScenarioStore(initial: scenario);
    repo = DemoSubscriptionsRepository(store, testClock);
    subscriptions = SubscriptionsCubit(
      getProfile: GetProfileUseCase(repo),
      getMembership: GetMembershipUseCase(repo),
      getClaudeAccounts: GetClaudeAccountsUseCase(repo),
      clock: testClock,
    );
  }

  late final DemoScenarioStore store;
  late final DemoSubscriptionsRepository repo;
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
