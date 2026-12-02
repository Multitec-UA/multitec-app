// Round 2 audits (R2-design, R2-functional, R2-security) and backlog
// M-11..M-14: one test per app-side fix that a widget test can show.
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/auth/presentation/widgets/privacy_policy_text.dart';
import 'package:multitec_app/features/events/data/repositories/http_events_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/links/presentation/widgets/link_texts.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/http_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/visitors_only.dart';

import '../../helpers/pump_mt.dart';

class _FixedNotices implements NotificationsRepository {
  _FixedNotices(this.items);
  final List<AppNotification> items;

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      Success(items);

  @override
  Future<Result<Unit, Failure>> markAllRead() async => const Success(unit);
}

class _MockApi extends Mock implements NetworkService {}

/// A list that never arrives: the screen stays on its first load.
class _NeverServices implements ServicesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

class _NeverLinks implements LinksRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

/// The server's answer to a visitor: `404 {"code": "not_member"}`.
class _VisitorPreview extends DemoSubscriptionsRepository {
  _VisitorPreview()
    : super(DemoScenarioStore(initial: DemoScenario.notMember), testClock);

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() async =>
      const Error(AppFailure(code: 'http_404:not_member'));
}

/// Builds the widget inside the app's theme and l10n and gives it to [check].
Future<void> _withContext(
  WidgetTester tester,
  void Function(BuildContext context) check, {
  Locale locale = const Locale('es'),
}) async {
  await tester.pumpMt(
    Builder(
      builder: (context) {
        check(context);
        return const SizedBox.shrink();
      },
    ),
    locale: locale,
  );
}

void main() {
  tearDown(() async {
    if (GetIt.instance.isRegistered<ServerFeatures>()) {
      await GetIt.instance.reset();
    }
  });

  // R2-3 / R2-functional 2: calendar days, never "hoy" for a later date.
  group('Avisos dates', () {
    AppNotification notice(String id, DateTime at) => AppNotification(
      id: id,
      kind: NotificationKind.event,
      title: 'Aviso $id',
      detail: 'detalle',
      at: at,
    );

    testWidgets('today, tomorrow, a later day and the past', (tester) async {
      // testNow: Saturday 28 Nov 2026, 10:00.
      final cubit = NotificationsCubit(
        _FixedNotices([
          notice('a', DateTime(2026, 11, 28, 20)),
          notice('b', DateTime(2026, 11, 29, 9)),
          notice('c', DateTime(2026, 12, 2, 12)),
          notice('d', DateTime(2026, 11, 25, 12)),
        ]),
        testClock,
      );
      addTearDown(cubit.close);
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider.value(value: cubit)],
      );
      // A tall phone: all four rows on one screen.
      tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
      await tester.pumpAndSettle();
      expect(find.text('hoy'), findsOneWidget);
      expect(find.text('mañana'), findsOneWidget);
      expect(find.text('mié 2 dic'), findsOneWidget);
      expect(find.textContaining('hace 3'), findsOneWidget);
    });
  });

  // R2-functional 3: the feed's date at 00:00 against "now" at 10:00.
  testWidgets('Minecraft counts calendar days, as the portal does', (
    tester,
  ) async {
    final cubit = MinecraftCubit(DemoServicesRepository(testClock), testClock);
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpMt(
      const MinecraftScreen(clock: testClock),
      providers: [BlocProvider.value(value: cubit)],
    );
    // The demo access ends 312 calendar days after today (a date, 00:00).
    await tester.scrollTo(find.textContaining('Tu acceso vale'));
    expect(find.text('Tu acceso vale 312 días más'), findsOneWidget);
  });

  // R2-functional 8: paid more than a year ahead, no year strip.
  testWidgets('no year strip for a fee paid more than a year ahead', (
    tester,
  ) async {
    MembershipSubscription fee(DateTime until) => MembershipSubscription(
      state: MembershipState.active,
      amountCents: 1200,
      currency: 'EUR',
      paidUntil: until,
      autoRenew: true,
    );
    Future<void> pump(DateTime until) => tester.pumpMt(
      Scaffold(
        body: SingleChildScrollView(
          child: FeeSubscriptionCard(
            membership: fee(until),
            now: testNow,
            nav: PlanesNavigation.none(),
            manage: true,
          ),
        ),
      ),
    );
    await pump(DateTime(2028, 10, 21));
    expect(find.byType(MtYearHexStrip), findsNothing);
    await pump(DateTime(2027, 6));
    expect(find.byType(MtYearHexStrip), findsOneWidget);
  });

  // R2-2: chips are one row of small boxes, not four full-width bars.
  testWidgets('Servicios chips stay small and share one row at 360', (
    tester,
  ) async {
    await tester.pumpMt(
      Scaffold(
        body: MtChips<int?>(
          options: const [
            (null, 'Todo'),
            (1, 'Multitec'),
            (2, 'Google'),
            (3, 'Comunidad'),
          ],
          selected: null,
          onSelected: (_) {},
        ),
      ),
    );
    // The test font is wider than Ubuntu, so the one-row check runs wider.
    tester.view.physicalSize = const Size(600 * 3, 800 * 3);
    await tester.pump();
    final todo = tester.getRect(find.text('Todo'));
    final comunidad = tester.getRect(find.text('Comunidad'));
    expect(todo.top, comunidad.top);
    for (final l in ['Todo', 'Multitec', 'Google', 'Comunidad']) {
      final chip = tester.getSize(
        find.ancestor(of: find.text(l), matching: find.byType(InkWell)),
      );
      // Far from the 358 px bars of R2-2, even in the wide test font.
      expect(chip.width, lessThan(160), reason: l);
      expect(chip.height, greaterThanOrEqualTo(44), reason: l);
    }
  });

  // R2-8: every segmented option is a 44 px target.
  testWidgets('segmented options are 44 px tall targets', (tester) async {
    var picked = 0;
    await tester.pumpMt(
      Scaffold(
        body: MtSegmented<int>(
          options: const [(0, 'Sistema', null), (1, 'Claro', null)],
          selected: 0,
          onSelected: (v) => picked = v,
        ),
      ),
    );
    final target = find.ancestor(
      of: find.text('Claro'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
    // A tap on the top edge of the target, outside the 38 px fill, counts.
    await tester.tapAt(tester.getTopLeft(target) + const Offset(20, 1));
    expect(picked, 1);
  });

  group('Servicios search (R2-7)', () {
    Future<ServicesCubit> pump(WidgetTester tester, {bool load = true}) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = ServicesCubit(
        services: load ? DemoServicesRepository(testClock) : _NeverServices(),
        links: load ? DemoLinksRepository() : _NeverLinks(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(cubit.close);
      if (load) await cubit.load();
      await tester.pumpMt(
        Scaffold(
          body: ServicesScreen(
            claudeNav: ClaudeNav.none(),
            onMinecraft: () {},
            clock: testClock,
          ),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: cubit),
        ],
      );
      return cubit;
    }

    testWidgets('no count before the list is in', (tester) async {
      await pump(tester, load: false);
      expect(find.text('Buscar servicios'), findsOneWidget);
      expect(find.textContaining('Buscar en'), findsNothing);
    });

    testWidgets('the count once loaded, with the right plural', (tester) async {
      await pump(tester);
      expect(find.textContaining(RegExp(r'Buscar en \d+ servicios')), findsOne);
      expect(find.text('Buscar servicios'), findsNothing);
    });
  });

  // R2-4: a multi-day event says its range once.
  testWidgets('Próximo evento: a range is not repeated after the day', (
    tester,
  ) async {
    final range = MtEvent(
      id: 'h',
      title: 'Hackathon',
      startsAt: DateTime(2026, 11, 26),
      endsAt: DateTime(2026, 12, 3),
      allDay: true,
      category: EventCategory.gamejam,
    );
    final timed = MtEvent(
      id: 't',
      title: 'Charla',
      startsAt: DateTime(2026, 11, 26, 18, 30),
      category: EventCategory.talk,
    );
    late String a;
    late String b;
    await _withContext(tester, (context) {
      a = eventCompactWhen(context, range);
      b = eventCompactWhen(context, timed);
    });
    expect(a, '26 nov – 3 dic');
    expect(b, 'jue 26 nov · 18:30');
  });

  // R2-5: "Añadir cuenta" never wraps; the buttons stack when it would.
  testWidgets('band buttons stack when "Añadir cuenta" cannot fit', (
    tester,
  ) async {
    final c = DemoClaudeAccounts(DemoClaude.premium).build(testNow);
    Future<void> pump() => tester.pumpMt(
      Scaffold(
        body: ClaudeBandActions(claude: c, nav: ClaudeNav.none()),
      ),
    );
    expect(c.canAdd, isTrue);
    await pump();
    final manage = tester.getRect(find.text('Gestionar'));
    final add = tester.getRect(find.text('Añadir cuenta'));
    expect(add.top, greaterThan(manage.bottom));
    // One line: the label is as tall as one line of 16 px text.
    expect(add.height, lessThan(24));
    tester.view.physicalSize = const Size(800 * 3, 844 * 3);
    await tester.pump();
    expect(
      tester.getRect(find.text('Añadir cuenta')).top,
      tester.getRect(find.text('Gestionar')).top,
    );
  });

  // R2-6: no promised notice without a waitlist; one clean sentence.
  group('programme full', () {
    const full = ClaudeAccounts(
      accounts: [],
      addBlocked: ClaudeAddBlocked.programmeFull,
      capacityFree: 0,
      capacityTotal: 150,
    );

    testWidgets('waitlist off: no notice promised, no button', (tester) async {
      GetIt.instance.registerSingleton(ServerFeatures.none());
      await tester.pumpMt(
        Scaffold(
          body: ClaudeSell(
            claude: full,
            nav: ClaudeNav(
              manage: () {},
              choose: () {},
              add: () {},
              portal: (_) {},
              waitlist: () {},
            ),
          ),
        ),
      );
      expect(find.textContaining('Vuelve a mirar más adelante'), findsOne);
      expect(find.textContaining('Recibes un aviso'), findsNothing);
      expect(find.text('Avisarme'), findsNothing);
    });

    testWidgets('the add note is one sentence with a full stop', (
      tester,
    ) async {
      late String? note;
      await _withContext(tester, (context) {
        note = claudeAddBlockedNote(context, full);
      });
      expect(note, 'No quedan cuentas libres ahora.');
    });
  });

  // R2-10: one board link, one name and one icon everywhere.
  testWidgets('the Junta tab names the CMS like Servicios', (tester) async {
    final cms = QuickLink(
      id: 'cms',
      title: 'CMS de la web',
      url: Uri.parse('https://admin.multitecua.com'),
      category: QuickLinkCategory.board,
    );
    await tester.pumpMt(
      Scaffold(
        body: Builder(
          builder: (context) => Row(
            children: [Icon(linkIcon(cms)), Text(linkTexts(context, cms).$1)],
          ),
        ),
      ),
    );
    expect(find.text('Gestor de la web'), findsOneWidget);
    expect(find.text('CMS de la web'), findsNothing);
    expect(find.byIcon(Icons.edit), findsOneWidget);
  });

  // R2-11: a member who opens /join or /application lands on the fee.
  group('visitor-only pages', () {
    Future<int> pump(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      var sent = 0;
      await tester.pumpMt(
        VisitorsOnly(onMember: () => sent++, child: const Text('JOIN')),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      await tester.pump();
      return sent;
    }

    testWidgets('a member is sent on, once', (tester) async {
      expect(await pump(tester, DemoScenario.active), 1);
      expect(find.text('JOIN'), findsNothing);
    });

    testWidgets('a visitor stays', (tester) async {
      expect(await pump(tester, DemoScenario.notMember), 0);
      expect(find.text('JOIN'), findsOneWidget);
    });
  });

  // R2-functional 10: a visitor on /fee/cancel reads "No eres socio".
  testWidgets('cancel fee as a visitor says so, not "could not load"', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.notMember);
    addTearDown(kit.dispose);
    final repo = _VisitorPreview();
    addTearDown(repo.dispose);
    final cubit = CancellationCubit(
      PreviewCancellationUseCase(repo),
      CancelMembershipUseCase(repo),
    );
    addTearDown(cubit.close);
    await cubit.loadPreview();
    await tester.pumpMt(
      BlocProvider.value(
        value: cubit,
        child: CancelFeeScreen(onDone: () {}),
      ),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    expect(find.text('No eres socio'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });

  // R2-functional 5: provisional and month-only events.
  group('events with a date to confirm', () {
    test('the API fields are read; a month is never a day', () {
      final month = HttpEventsRepository.fromJson({
        'id': 'explorer',
        'title': 'Explorer',
        'starts_at': '2027-01',
        'tentative': true,
        'date_precision': 'month',
      });
      expect(month.monthOnly, isTrue);
      expect(month.tentative, isTrue);
      expect(month.startsAt, DateTime(2027));
      // Over only when January is over.
      expect(month.isPast(DateTime(2027, 1, 20)), isFalse);
      expect(month.isPast(DateTime(2027, 2)), isTrue);
      final day = HttpEventsRepository.fromJson({
        'id': 'feria',
        'title': 'Feria',
        'starts_at': '2026-12-10',
        'tentative': true,
      });
      expect(day.tentative, isTrue);
      expect(day.monthOnly, isFalse);
    });

    test("the server's month shape (F4): first day, last day, precision", () {
      final e = HttpEventsRepository.fromJson({
        'id': 'explorer',
        'title': 'Explorer',
        'starts_at': '2027-01-01T00:00',
        'ends_at': '2027-01-31T23:59',
        'all_day': true,
        'tentative': false,
        'date_precision': 'month',
      });
      expect(e.monthOnly, isTrue);
      expect(e.dateUnconfirmed, isTrue);
      expect(e.isPast(DateTime(2027, 1, 31, 12)), isFalse);
      expect(HttpEventsRepository.eventsPath, contains('include=tentative'));
    });

    testWidgets('labelled "Fecha por confirmar", no time', (tester) async {
      final tentative = MtEvent(
        id: 'g',
        title: 'Gamejam',
        startsAt: DateTime(2027, 1, 29),
        endsAt: DateTime(2027, 1, 31),
        allDay: true,
        tentative: true,
        category: EventCategory.gamejam,
      );
      final month = MtEvent(
        id: 'e',
        title: 'Explorer',
        startsAt: DateTime(2027),
        allDay: true,
        monthOnly: true,
        category: EventCategory.talk,
      );
      late String a;
      late String b;
      late String c;
      await _withContext(tester, (context) {
        a = eventCardWhen(context, tentative)!;
        b = eventCardWhen(context, month)!;
        c = eventWhen(context, month);
      });
      expect(a, '29 ene – 31 ene · Fecha por confirmar');
      expect(b, 'ene 2027 · Fecha por confirmar');
      expect(c, 'ene 2027 · Fecha por confirmar');
    });
  });

  // R2-security 1, app side: every write is JSON and none uses the id-less
  // seat routes, so the server can refuse form posts and drop those routes.
  group('writes', () {
    test('a write without fields still sends a JSON object', () async {
      final api = _MockApi();
      Object? sent;
      when(
        () => api.post<dynamic>(
          any(),
          data: any<dynamic>(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        sent = inv.namedArguments[#data];
        return Response<dynamic>(
          data: <String, dynamic>{},
          statusCode: 200,
          requestOptions: RequestOptions(path: '/v1/membership/resume'),
        );
      });
      final repo = HttpSubscriptionsRepository(api, testClock);
      await repo.resumeMembership();
      expect(sent, isA<Map<String, dynamic>>());
    });

    test('nothing in lib/ calls an id-less /claude/seat/ route', () {
      final hits = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (f.readAsStringSync().contains("'/v1/claude/seat/")) {
          hits.add(f.path);
        }
      }
      expect(hits, isEmpty);
    });
  });

  // M-11: no link to an unrelated site while Multitec has no privacy page.
  testWidgets('no privacy link without a real page', (tester) async {
    await tester.pumpMt(const Scaffold(body: PrivacyPolicyText()));
    expect(find.byType(RichText), findsNothing);
    await tester.pumpMt(
      const Scaffold(body: PrivacyPolicyText(url: 'https://example.org/p')),
    );
    expect(
      find.textContaining('política de privacidad', findRichText: true),
      findsOneWidget,
    );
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

  test('Clock helper counts calendar days', () {
    // The feed's 2027-08-23 against 29 Nov 2026 at 14:00: 267, not 266.
    expect(DateTime(2027, 8, 23).daysSince(DateTime(2026, 11, 29, 14)), 267);
  });

  // M-14: on Android, "Correo" opens the Gmail app; the web page otherwise.
  group('Gmail', () {
    test('only mail.google.com on Android goes to Gmail', () {
      final mail = Uri.parse('https://mail.google.com/');
      expect(
        ownerAppOf(mail, web: false, platform: TargetPlatform.android),
        'com.google.android.gm',
      );
      expect(
        ownerAppOf(mail, web: true, platform: TargetPlatform.android),
        isNull,
      );
      expect(
        ownerAppOf(mail, web: false, platform: TargetPlatform.iOS),
        isNull,
      );
      expect(
        ownerAppOf(
          Uri.parse('https://drive.google.com/'),
          web: false,
          platform: TargetPlatform.android,
        ),
        isNull,
      );
    });

    test('asks Android for the Gmail app first', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appsChannel, (call) async {
            calls.add(call);
            return true;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(appsChannel, null),
      );
      expect(
        await launchExternal(Uri.parse('https://mail.google.com/')),
        isTrue,
      );
      expect(calls.single.method, 'openApp');
      expect(calls.single.arguments, {'package': 'com.google.android.gm'});
    });
  });

  // R2-functional 6: the button says where it goes; the note says the type
  // is picked again there.
  testWidgets('first account: continue on claude-seats, type named', (
    tester,
  ) async {
    late String button;
    late String note;
    await _withContext(tester, (context) {
      button = AppLocalizations.of(context).clContinueSeats;
      note = AppLocalizations.of(context).clSeatsNote('Estándar', '9,67 €');
    });
    expect(button, 'Continuar en claude.multitecua.com');
    expect(note, contains('Estándar'));
    expect(note, isNot(contains('Se abre Stripe')));
  });
}
