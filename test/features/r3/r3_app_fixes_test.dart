// Round 3 audits (R3-functional 1-5, R3-design 1-4): one test per app-side
// fix that a widget test can show.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/me/presentation/widgets/help_sheet.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_choose_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_manage_screen.dart';

import '../../helpers/pump_mt.dart';

/// A domain account that is in no member feed, as `/me` answers it on the
/// web: role visitor, no name; `/claude/seats` says `not_member`.
class _WebVisitor extends DemoSubscriptionsRepository {
  _WebVisitor()
    : super(DemoScenarioStore(initial: DemoScenario.notMember), testClock);

  @override
  Future<Result<MemberProfile, Failure>> getProfile() async => const Success(
    MemberProfile(
      firstName: '',
      role: MemberRole.visitor,
      emailDomain: 'multitecua.com',
    ),
  );

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    final base = (await super.getClaudeAccounts()).tryGetSuccess()!;
    return Success(
      ClaudeAccounts(
        accounts: const [],
        tiers: base.tiers,
        addBlocked: ClaudeAddBlocked.notMember,
        capacityFree: 100,
        capacityTotal: 150,
      ),
    );
  }
}

Future<SubscriptionsCubit> _visitorCubit({bool load = true}) async {
  final repo = _WebVisitor();
  addTearDown(repo.dispose);
  final cubit = SubscriptionsCubit(
    getProfile: GetProfileUseCase(repo),
    getMembership: GetMembershipUseCase(repo),
    getClaudeAccounts: GetClaudeAccountsUseCase(repo),
    clock: testClock,
  );
  addTearDown(cubit.close);
  if (load) await cubit.load();
  return cubit;
}

/// The Claude account actions on the same visitor repository.
ClaudeAccountsCubit _visitorActions() {
  final repo = _WebVisitor();
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
}

/// The member's Minecraft answer when they have no row in the access feed.
class _NoAccess extends DemoServicesRepository {
  _NoAccess() : super(testClock);

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() async =>
      const Success(
        ServiceStatus(
          online: true,
          playersOnline: 2,
          playersMax: 20,
          version: '26.3',
        ),
      );
}

Future<void> _pumpMinecraft(
  WidgetTester tester, {
  SubscriptionsCubit? subs,
  VoidCallback? onJoin,
}) async {
  final cubit = MinecraftCubit(_NoAccess(), testClock);
  addTearDown(cubit.close);
  await cubit.load();
  await tester.pumpMt(
    MinecraftScreen(clock: testClock, onJoin: onJoin),
    providers: [
      BlocProvider.value(value: cubit),
      if (subs != null) BlocProvider.value(value: subs),
    ],
  );
}

void main() {
  // R3-functional 1: the calendar gets the Madrid wall clock with its zone,
  // so a device on another zone does not move the event.
  group('Añadir al calendario', () {
    test('a timed event: wall clock and ctz, no UTC instant', () {
      final e = MtEvent(
        id: 'entrena',
        title: 'Entrena tu negocio',
        startsAt: DateTime(2026, 11, 30, 12),
        endsAt: DateTime(2026, 11, 30, 13),
        category: EventCategory.talk,
      );
      final q = googleCalendarUrl(e).queryParameters;
      expect(q['dates'], '20261130T120000/20261130T130000');
      expect(q['ctz'], 'Europe/Madrid');
    });

    test('no end: two hours, same zone', () {
      final e = MtEvent(
        id: 'x',
        title: 'X',
        startsAt: DateTime(2026, 12, 5, 18, 30),
        category: EventCategory.talk,
      );
      expect(
        googleCalendarUrl(e).queryParameters['dates'],
        '20261205T183000/20261205T203000',
      );
    });

    test('an all-day event keeps dates only, end exclusive, no zone', () {
      final e = MtEvent(
        id: 'hack',
        title: 'Hackathon',
        startsAt: DateTime(2026, 11, 26),
        endsAt: DateTime(2026, 12, 3),
        allDay: true,
        category: EventCategory.gamejam,
      );
      final q = googleCalendarUrl(e).queryParameters;
      expect(q['dates'], '20261126/20261204');
      expect(q.containsKey('ctz'), isFalse);
    });
  });

  // R3-functional 2, app side: the months of a programme are shown.
  testWidgets('a month-only programme shows its months', (tester) async {
    final programme = MtEvent(
      id: 'explorer',
      title: 'Explorer',
      startsAt: DateTime(2027),
      endsAt: DateTime(2027, 4, 30, 23, 59),
      allDay: true,
      monthOnly: true,
      category: EventCategory.talk,
    );
    final oneMonth = MtEvent(
      id: 'm',
      title: 'M',
      startsAt: DateTime(2027),
      endsAt: DateTime(2027, 1, 31, 23, 59),
      allDay: true,
      monthOnly: true,
      category: EventCategory.talk,
    );
    late String detail;
    late String card;
    late String single;
    await tester.pumpMt(
      Builder(
        builder: (context) {
          detail = eventWhen(context, programme);
          card = eventCardWhen(context, programme)!;
          single = eventWhen(context, oneMonth);
          return const SizedBox.shrink();
        },
      ),
    );
    expect(detail, 'ene 2027 – abr 2027 · Fecha por confirmar');
    expect(card, 'ene 2027 – abr 2027 · Fecha por confirmar');
    expect(single, 'ene 2027 · Fecha por confirmar');
    // Still listed in February: the app reads the server's end.
    expect(programme.isPast(DateTime(2027, 2, 1, 9)), isFalse);
  });

  // R3-design 1: no access row is not "caduca hoy".
  group('Minecraft without access', () {
    testWidgets('a member: one sentence, no ring, no day count', (
      tester,
    ) async {
      await _pumpMinecraft(tester);
      await tester.scrollTo(
        find.text('Todavía no has autorizado ninguna conexión.'),
      );
      expect(find.text('Tu acceso caduca hoy'), findsNothing);
      expect(find.textContaining('Tu acceso vale'), findsNothing);
      expect(find.text('días'), findsNothing);
      expect(
        find.text('Todavía no has autorizado ninguna conexión.'),
        findsOneWidget,
      );
      expect(find.text('SIN ACCESO'), findsOneWidget);
      // The way to do it stays (the app's own allowlist here, no server
      // features registered; the web build sends to minecraft.multitecua.com).
      expect(
        find.text('Permite tu IP actual para jugar desde aquí.'),
        findsOneWidget,
      );
      expect(find.text('Permitir mi IP actual'), findsOneWidget);
    });

    testWidgets('a visitor: Minecraft is for members, with the way in', (
      tester,
    ) async {
      final subs = await _visitorCubit();
      var joined = 0;
      await _pumpMinecraft(tester, subs: subs, onJoin: () => joined++);
      await tester.scrollTo(find.text('Minecraft es para socios.'));
      expect(find.text('Minecraft es para socios.'), findsOneWidget);
      expect(find.text('Tu acceso caduca hoy'), findsNothing);
      expect(find.text('Gestionar mis conexiones'), findsNothing);
      expect(find.text('Direcciones autorizadas'), findsNothing);
      await tester.scrollTo(find.text('Únete a Multitec'));
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });
  });

  // A deep link to /minecraft before anything loaded the profile: no member
  // text first, then the visitor's.
  testWidgets(
    'Minecraft opened first: the visitor text once the profile is in',
    (tester) async {
      final subs = await _visitorCubit(load: false);
      await _pumpMinecraft(tester, subs: subs, onJoin: () {});
      expect(
        find.text('Todavía no has autorizado ninguna conexión.'),
        findsNothing,
      );
      await tester.pumpAndSettle();
      await tester.scrollTo(find.text('Minecraft es para socios.'));
      expect(find.text('Minecraft es para socios.'), findsOneWidget);
    },
  );

  // R3-design 2 / R3-functional 3: a visitor on the Claude screens reads
  // why and has a way on.
  group('Claude as a visitor', () {
    testWidgets('/seat/request: the reason and "Únete a Multitec"', (
      tester,
    ) async {
      final subs = await _visitorCubit();
      var joined = 0;
      await tester.pumpMt(
        ClaudeChooseScreen(onJoin: () => joined++),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: _visitorActions()),
        ],
      );
      await tester.pump();
      expect(find.textContaining('No se puede pedir una cuenta.'), findsOne);
      expect(
        find.textContaining(
          'Las cuentas de Claude son para socios. Hazte socio primero.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });

    testWidgets('/seat: the band sells both and offers to join', (
      tester,
    ) async {
      final subs = await _visitorCubit();
      var joined = 0;
      await tester.pumpMt(
        ClaudeManageScreen(
          onAdd: () {},
          onChoose: () {},
          onJoin: () => joined++,
        ),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: _visitorActions()),
        ],
      );
      await tester.pump();
      expect(
        find.text(
          'Las cuentas de Claude son para socios. Hazte socio primero.',
        ),
        findsOneWidget,
      );
      await tester.scrollTo(find.text('Únete a Multitec'));
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });
  });

  // R3-design 3 and R3-functional 5: the visitor's card has no blank line;
  // "Ayuda y sugerencias" offers the mail to the board first.
  group('Yo', () {
    Future<void> pumpYo(WidgetTester tester, SubscriptionsCubit subs) async {
      final settings = FakeSettingsRepository();
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await notifications.load();
      final theme = ThemeCubit(settings);
      final locale = LocaleCubit(settings);
      addTearDown(theme.close);
      addTearDown(locale.close);
      await tester.pumpMt(
        Scaffold(
          body: Builder(
            builder: (context) => YoScreen(
              nav: YoNavigation(
                fee: () {},
                application: () {},
                notifications: () {},
                help: () => showHelpSheet(context),
                leave: () {},
                signOut: () {},
              ),
              clock: testClock,
            ),
          ),
        ),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: notifications),
          BlocProvider.value(value: theme),
          BlocProvider.value(value: locale),
          BlocProvider(create: (_) => NotificationPrefsCubit(MemoryStorage())),
        ],
      );
    }

    testWidgets('a visitor without a name: "Aún no eres socio"', (
      tester,
    ) async {
      await pumpYo(tester, await _visitorCubit());
      expect(find.text('VISITANTE'), findsOneWidget);
      expect(find.text('Aún no eres socio'), findsOneWidget);
      expect(find.text(''), findsNothing);
    });

    testWidgets('help: mail to the board first, then the guides', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await pumpYo(tester, kit.subscriptions);
      await tester.scrollTo(find.text('Ayuda y sugerencias'));
      await tester.tap(find.text('Ayuda y sugerencias'));
      await tester.pumpAndSettle();
      final mail = find.text('Escribir a la junta');
      final guides = find.text('Ver las guías para socios');
      expect(mail, findsOneWidget);
      expect(guides, findsOneWidget);
      expect(find.text('direccion@multitecua.com'), findsOneWidget);
      expect(
        tester.getTopLeft(mail).dy,
        lessThan(tester.getTopLeft(guides).dy),
      );
      expect(helpGuidesUrl.toString(), 'https://info.multitecua.com/');
    });
  });

  // R3-design 4 and R3-functional 4: copy that says what is there.
  group('copy', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('lib/core/l10n/arb/app_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;

    test('the phone sign-in says "cuentas de Claude", never "asiento"', () {
      expect(
        arb('es')['signInWelcomeDescription'],
        contains('cuentas de Claude'),
      );
      expect(arb('es')['signInWelcomeDescription'], isNot(contains('asiento')));
      expect(
        arb('en')['signInWelcomeDescription'],
        contains('Claude accounts'),
      );
      expect(arb('en')['signInWelcomeDescription'], isNot(contains('seat')));
    });

    test('the Drive row names the member own Drive, which it opens', () {
      final doc =
          jsonDecode(File('server/app/data/links.json').readAsStringSync())
              as Map<String, dynamic>;
      final links = doc['links'] as List<dynamic>;
      final drive = links.firstWhere((l) => (l as Map)['id'] == 'drive') as Map;
      expect(drive['url'], 'https://drive.google.com/drive/my-drive');
      for (final text in [
        drive['title'],
        drive['description'],
        arb('es')['svDriveTitle'],
        arb('es')['svDriveSub'],
      ]) {
        expect(text, isNot(contains('asociación')));
        expect(text, isNot(contains('Multitec')));
      }
      expect(arb('es')['svDriveTitle'], 'Tu Drive');
      expect(arb('en')['svDriveTitle'], 'Your Drive');
    });
  });
}
