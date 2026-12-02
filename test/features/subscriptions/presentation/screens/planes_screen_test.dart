import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/failing_repository.dart';
import '../../../../helpers/not_member_api.dart';
import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

class _MockEventsRepository extends Mock implements EventsRepository {}

class _MockGetAnnouncementsUseCase extends Mock
    implements GetAnnouncementsUseCase {}

void main() {
  Future<void> pumpHome(
    WidgetTester tester,
    Locale locale, {
    double width = 390,
    AgendaCubit? agenda,
    AnnouncementsCubit? notices,
  }) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    tester.view
      ..physicalSize = Size(width * 3, 844 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
          BlocProvider<AgendaCubit>(create: (_) => agenda ?? demoAgendaCubit()),
          BlocProvider<AnnouncementsCubit>(
            create: (_) => notices ?? demoAnnouncementsCubit(),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: themeLight,
          home: PlanesScreen(
            nav: PlanesNavigation.none(),
            claudeNav: ClaudeNav.none(),
            clock: testClock,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Planes v2', () {
    Future<TestKit> pumpPlanes(WidgetTester tester, DemoClaude kind) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = kind;
      await kit.subscriptions.load();
      await tester.pumpMt(
        Scaffold(
          body: PlanesScreen(
            nav: PlanesNavigation.none(),
            claudeNav: ClaudeNav.none(),
            clock: testClock,
            showNextUp: false,
          ),
        ),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      return kit;
    }

    testWidgets('no account: the band sells both tiers', (tester) async {
      await pumpPlanes(tester, DemoClaude.none);
      await tester.scrollTo(find.text('Elegir mi cuenta de Claude'));
      expect(find.text('Claude Estándar'), findsOneWidget);
      expect(find.text('Claude Premium'), findsOneWidget);
      expect(find.text('Elegir mi cuenta de Claude'), findsOneWidget);
      expect(find.textContaining('Quedan 23 cuentas libres'), findsOneWidget);
    });

    testWidgets('one account: add is offered next to manage', (tester) async {
      await pumpPlanes(tester, DemoClaude.premium);
      await tester.scrollTo(find.text('Añadir cuenta'));
      expect(find.text('Gestionar'), findsOneWidget);
      expect(find.text('Añadir cuenta'), findsOneWidget);
      expect(find.byType(MtSeatRow), findsOneWidget);
    });

    testWidgets('two accounts: no add, the reason, totals and two dates', (
      tester,
    ) async {
      await pumpPlanes(tester, DemoClaude.two);
      await tester.scrollTo(find.textContaining('el máximo por socio'));
      expect(find.text('Añadir cuenta'), findsNothing);
      expect(find.byType(MtSeatRow), findsNWidgets(2));
      expect(find.text('55,00 €'), findsOneWidget);
      // Each account its own day: the 26th and the 28th.
      expect(find.textContaining('26 dic'), findsWidgets);
      expect(find.textContaining('28 dic'), findsWidgets);
    });

    testWidgets('a failed charge comes first, with its own button', (
      tester,
    ) async {
      await pumpPlanes(tester, DemoClaude.failed);
      expect(find.byType(ClaudeFailedAlarm), findsOneWidget);
      expect(find.text('Cambiar tarjeta'), findsOneWidget);
      final alarm = tester.getTopLeft(find.byType(ClaudeFailedAlarm));
      final fee = tester.getTopLeft(find.byType(FeeSubscriptionCard));
      expect(alarm.dy < fee.dy, isTrue);
      await tester.scrollTo(find.text('Claude Estándar, pendiente'));
      expect(find.text('Claude Estándar, pendiente'), findsOneWidget);
    });

    testWidgets('a cancelling account leaves the total', (tester) async {
      await pumpPlanes(tester, DemoClaude.oneEnds);
      await tester.scrollTo(find.textContaining('no se cobra más'));
      expect(find.text('45,00 €'), findsWidgets);
      expect(find.textContaining('La Estándar no se cobra más'), findsWidgets);
    });
  });

  group('Planes per breakpoint', () {
    Future<void> pumpPlanes(WidgetTester tester, double w, double h) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      size(tester, w, h);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
            BlocProvider<AgendaCubit>(create: (_) => demoAgendaCubit()),
            BlocProvider<AnnouncementsCubit>(
              create: (_) => demoAnnouncementsCubit(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: themeLight,
            home: PlanesScreen(
              nav: PlanesNavigation.none(),
              claudeNav: ClaudeNav.none(),
              clock: testClock,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('phone 390: one list, no desktop frame', (tester) async {
      await pumpPlanes(tester, 390, 844);
      expect(find.byType(MtDesktopPage), findsNothing);
      expect(find.byType(MtGrid), findsNothing);
      expect(find.text('TUS PLANES'), findsNothing);
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    for (final w in [1280.0, 1440.0, 1920.0]) {
      testWidgets('desktop $w: two columns with tops in line', (tester) async {
        await pumpPlanes(tester, w, 1200);
        expect(find.byType(MtDesktopPage), findsOneWidget);
        expect(find.byType(MtGrid), findsOneWidget);
        final plans = tester.getRect(find.text('TUS PLANES'));
        final charges = tester.getRect(find.text('PRÓXIMOS COBROS'));
        expect(plans.top, charges.top);
        expect(charges.left, greaterThan(plans.right));
        // 7/5 from 1440, 6/6 below.
        final grid = tester.getRect(find.byType(MtGrid));
        final leftW = charges.left - 24 - grid.left;
        expect(leftW, closeTo(mtSpanWidth(grid.width, w >= 1440 ? 7 : 6), 1));
      });
    }
  });
  // R4-functional 1: the band's buttons on Planes did nothing.
  group('Planes: the Claude band buttons lead somewhere', () {
    setUp(() {
      locator
        ..registerSingleton<Clock>(testClock)
        ..registerSingleton<EventsRepository>(DemoEventsRepo(testClock))
        ..registerSingleton<AnnouncementsRepository>(
          DemoAnnouncementsRepo(testClock),
        );
    });
    tearDown(() async {
      await locator.unregister<Clock>();
      await locator.unregister<EventsRepository>();
      await locator.unregister<AnnouncementsRepository>();
    });

    for (final w in [390.0, 1440.0]) {
      testWidgets('"Gestionar" calls manage at $w', (tester) async {
        final kit = TestKit(DemoScenario.active);
        addTearDown(kit.dispose);
        await kit.subscriptions.load();
        var managed = 0;
        size(tester, w, 1600);
        await tester.pumpWidget(
          BlocProvider<SubscriptionsCubit>.value(
            value: kit.subscriptions,
            child: app(
              Scaffold(
                body: PlanesScreen(
                  nav: PlanesNavigation.none(),
                  claudeNav: ClaudeNav(
                    manage: () => managed++,
                    choose: () {},
                    add: () {},
                    portal: (_) {},
                  ),
                  clock: testClock,
                  showNextUp: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final btn = find.text('Gestionar');
        await tester.ensureVisible(btn.first);
        await tester.pumpAndSettle();
        await tester.tap(btn.first);
        expect(managed, 1);
      });
    }

    test('the router never hands a screen the do-nothing ClaudeNav', () {
      final src = File('lib/core/router/app_router.dart').readAsStringSync();
      expect(src, isNot(contains('ClaudeNav.none()')));
      // Planes and Servicios both get the real one.
      expect(
        'claudeNav: _claudeNav(context)'.allMatches(src).length,
        greaterThanOrEqualTo(2),
      );
    });
  });

  testWidgets('the page is called Planes (v2)', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      Scaffold(
        body: PlanesScreen(
          nav: PlanesNavigation.none(),
          claudeNav: ClaudeNav.none(),
          clock: testClock,
          showNextUp: false,
        ),
      ),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    expect(find.text('PLANES'), findsOneWidget);
    expect(find.text('TUS SUSCRIPCIONES'), findsNothing);
  });

  testWidgets('Planes shows the visitor screen, not an error', (tester) async {
    final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
    final cubit = SubscriptionsCubit(
      getProfile: GetProfileUseCase(repo),
      getMembership: GetMembershipUseCase(repo),
      getClaudeAccounts: GetClaudeAccountsUseCase(repo),
      clock: testClock,
    );
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.failure, isNull);
    expect(cubit.state.claudeFailure, isNull);

    await tester.pumpMt(
      Scaffold(
        body: PlanesScreen(
          nav: PlanesNavigation.none(),
          claudeNav: ClaudeNav.none(),
          clock: testClock,
          showNextUp: false,
        ),
      ),
      providers: [BlocProvider.value(value: cubit)],
    );
    expect(tester.takeException(), isNull);
    expect(find.text('No eres socio. Una cuota al año.'), findsOneWidget);
    expect(
      find.text('Las cuentas de Claude son para socios. Hazte socio primero.'),
      findsOneWidget,
    );
    expect(find.textContaining('Prohibido'), findsNothing);
  });
  group('partial failures', () {
    testWidgets('Stripe down: the fee card stays, the Claude card says so', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final repo = FailingRepository(inner: kit.repo)
        ..failing = false
        ..failSeat = true;
      final subs = SubscriptionsCubit(
        getProfile: GetProfileUseCase(repo),
        getMembership: GetMembershipUseCase(repo),
        getClaudeAccounts: GetClaudeAccountsUseCase(repo),
        clock: testClock,
      );
      addTearDown(subs.close);
      await subs.load();
      expect(subs.state.hasData, isTrue);
      expect(subs.state.claudeMissing, isTrue);
      expect(subs.state.isStale, isFalse);
      await tester.pumpMt(
        PlanesScreen(
          nav: PlanesNavigation.none(),
          claudeNav: ClaudeNav.none(),
          clock: testClock,
          showNextUp: false,
        ),
        providers: [BlocProvider<SubscriptionsCubit>.value(value: subs)],
      );
      expect(find.byType(FeeSubscriptionCard), findsOneWidget);
      expect(tester.widget<ClaudeBand>(find.byType(ClaudeBand)).failed, isTrue);
      expect(find.text('Sin plaza'), findsNothing);
    });
  });

  // M-12: the English Planes on a charge day fits a 390 px phone.
  testWidgets('English Planes on the charge day has no overflow', (
    tester,
  ) async {
    for (final kind in DemoClaude.values) {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = kind;
      await kit.subscriptions.load();
      await tester.pumpMt(
        Scaffold(
          body: PlanesScreen(
            nav: PlanesNavigation.none(),
            claudeNav: ClaudeNav.none(),
            clock: testClock,
            showNextUp: false,
          ),
        ),
        locale: const Locale('en'),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      expect(tester.takeException(), isNull, reason: kind.name);
    }
  });

  testWidgets('each item at the bottom of the home says what it is', (
    tester,
  ) async {
    await pumpHome(tester, const Locale('es'));
    expect(find.text('LO SIGUIENTE'), findsNothing);
    await tester.scrollUntilVisible(find.text('PRÓXIMO EVENTO'), 200);
    expect(find.text('PRÓXIMO EVENTO'), findsOneWidget);
    expect(find.text('Cena de socios'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);
    expect(find.text('ÚLTIMO AVISO'), findsOneWidget);
  });

  testWidgets('English titles', (tester) async {
    // A large phone: on the charge day the seat card's "Today" countdown
    // overflows 390 px in the test font, which is not what this test checks.
    await pumpHome(tester, const Locale('en'), width: 430);
    await tester.scrollUntilVisible(find.text('LATEST NOTICE'), 200);
    expect(find.text('NEXT EVENT'), findsOneWidget);
    expect(find.text('LATEST NOTICE'), findsOneWidget);
    expect(find.text('COMING UP'), findsNothing);
  });

  group('next event and latest notice come from the cubits', () {
    late EventsRepository events;
    late GetAnnouncementsUseCase getAnnouncements;

    setUp(() {
      events = _MockEventsRepository();
      getAnnouncements = _MockGetAnnouncementsUseCase();
    });

    Future<void> pumpWith(WidgetTester tester) => pumpHome(
      tester,
      const Locale('es'),
      agenda: AgendaCubit(events, testClock),
      notices: AnnouncementsCubit(getAnnouncements),
    );

    testWidgets('the soonest confirmed event and the newest member notice', (
      tester,
    ) async {
      when(() => events.getEvents()).thenAnswer(
        (_) async => Success([
          MtEvent(
            id: 'past',
            title: 'Ya pasado',
            startsAt: DateTime(2026, 11, 1, 18),
            category: EventCategory.talk,
          ),
          MtEvent(
            id: 'tentative',
            title: 'Por confirmar',
            startsAt: DateTime(2026, 11, 29, 18),
            category: EventCategory.talk,
            tentative: true,
          ),
          MtEvent(
            id: 'next',
            title: 'Charla de cohetes',
            startsAt: DateTime(2026, 12, 2, 18),
            category: EventCategory.rockets,
          ),
        ]),
      );
      when(() => getAnnouncements()).thenAnswer(
        (_) async => Success([
          Announcement(
            id: 'b',
            title: 'Solo junta',
            summary: '',
            publishedAt: DateTime(2026, 11, 27),
            boardOnly: true,
          ),
          Announcement(
            id: 'm',
            title: 'Asamblea general',
            summary: '',
            publishedAt: DateTime(2026, 11, 25),
          ),
        ]),
      );

      await pumpWith(tester);
      await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);

      expect(find.text('PRÓXIMO EVENTO'), findsOneWidget);
      expect(find.text('Charla de cohetes'), findsOneWidget);
      expect(find.text('Por confirmar'), findsNothing);
      expect(find.text('Ya pasado'), findsNothing);
      expect(find.text('Asamblea general'), findsOneWidget);
      expect(find.text('Solo junta'), findsNothing);
    });

    testWidgets('on failure: no event section and the empty notice row', (
      tester,
    ) async {
      const failure = GenericFailure(code: 'boom');
      when(
        () => events.getEvents(),
      ).thenAnswer((_) async => const Error(failure));
      when(
        () => getAnnouncements(),
      ).thenAnswer((_) async => const Error(failure));

      await pumpWith(tester);
      await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);

      expect(find.text('PRÓXIMO EVENTO'), findsNothing);
      expect(find.text('Sin avisos nuevos'), findsOneWidget);
    });
  });
  testWidgets('home renders both subscription cards', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      PlanesScreen(
        nav: PlanesNavigation.none(),
        claudeNav: ClaudeNav.none(),
        clock: testClock,
        showNextUp: false,
      ),
      providers: [subscriptionsProvider(kit)],
    );
    expect(find.text('PLANES'), findsOneWidget);
    expect(find.byKey(const ValueKey('fee-card-active')), findsOneWidget);
    expect(find.byType(ClaudeBand), findsOneWidget);
    // The demo member holds two accounts: one row each, in their espacios.
    await tester.scrollTo(find.textContaining('Multitecua-Teams'));
    expect(find.byType(MtSeatRow), findsNWidgets(2));
    expect(find.textContaining('MultitecUA'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Actualizado ahora'), 200);
    expect(find.text('Actualizado ahora'), findsOneWidget);
  });

  testWidgets('home shows the offline banner over stale data', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    // The next refresh fails: old data stays, marked as stale.
    kit.subscriptions.emit(
      kit.subscriptions.state.copyWith(status: RequestStatus.failure),
    );
    final later = testNow.add(const Duration(minutes: 4));
    await tester.pumpMt(
      PlanesScreen(
        nav: PlanesNavigation.none(),
        claudeNav: ClaudeNav.none(),
        clock: () => later,
        showNextUp: false,
      ),
      providers: [subscriptionsProvider(kit)],
    );
    expect(
      find.textContaining('Sin conexión. Datos de hace 4 min'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('Actualizado hace 4 min'), 200);
    expect(find.text('Actualizado hace 4 min'), findsOneWidget);
  });
}
