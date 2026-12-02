// Design round D3 (S-4, S-5, S-6, S-7, S-10): the v2 components and screens.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../helpers/pump_mt.dart';

/// The contract example of DESIGN-V2 ("API contract", `GET /claude/seats`).
Map<String, dynamic> contractJson() => {
  'seats': [
    {
      'id': 'sub_A1',
      'tier': 'premium',
      'state': 'active',
      'workspace': {'key': 'main', 'name': 'MultitecUA', 'charge_day': 28},
      'price_cents': 4500,
      'currency': 'EUR',
      'next_charge': {'date': '2026-12-28', 'amount_cents': 4500},
      'access_until': null,
      'card': {'brand': 'visa', 'last4': '4242'},
      'can_cancel': true,
      'can_resume': false,
    },
    {
      'id': 'sub_B2',
      'tier': 'standard',
      'state': 'past_due',
      'workspace': {
        'key': 'second',
        'name': 'Multitecua-Teams',
        'charge_day': 26,
      },
      'price_cents': 1000,
      'currency': 'EUR',
      'next_charge': {'date': '2026-12-26', 'amount_cents': 1000},
      'payment_failed_at': '2026-11-26',
      'amount_due_cents': 1000,
      'can_cancel': true,
      'can_resume': false,
    },
    // Unknown tier: the row is dropped, the screen still works.
    {
      'id': 'sub_C3',
      'tier': 'gold',
      'state': 'active',
      'workspace': {'key': 'x', 'name': 'X'},
    },
  ],
  'month_total_cents': 5500,
  'upcoming': [
    {
      'seat_id': 'sub_B2',
      'date': '2026-11-26',
      'amount_cents': 1000,
      'due': true,
    },
    {'seat_id': 'sub_B2', 'date': '2026-12-26', 'amount_cents': 1000},
    {'seat_id': 'sub_A1', 'date': '2026-12-28', 'amount_cents': 4500},
  ],
  'tiers': {
    'standard': {'price_cents': 1000, 'usage': '1.25', 'available': true},
    'premium': {
      'price_cents': 4500,
      'usage': '6.25',
      'list_price_cents': 9000,
      'available': true,
    },
  },
  'can_add': false,
  'add_blocked': 'all_workspaces_taken',
  'add_frees_on': null,
  'next_workspace': null,
  'first_charge': null,
  'capacity': {'free': 23, 'total': 150},
  'feed_age_seconds': 120,
};

void main() {
  group('GET /claude/seats parsing', () {
    test('reads every account with its own espacio and day', () {
      final c = ClaudeAccountsDto.fromJson(contractJson()).toDomain();
      expect(c.count, 2);
      expect(c.accounts.first.workspace.name, 'MultitecUA');
      expect(c.accounts.first.nextChargeDate, DateTime(2026, 12, 28));
      expect(c.accounts.last.workspace.chargeDay, 26);
      expect(c.accounts.last.state, ClaudeAccountState.pastDue);
      expect(c.pastDue?.id, 'sub_B2');
      expect(c.monthTotalCents, 5500);
      expect(c.addBlocked, ClaudeAddBlocked.allWorkspacesTaken);
      expect(c.canAdd, isFalse);
      expect(c.upcoming.first.due, isTrue);
      expect(c.nextCharge?.date, DateTime(2026, 12, 26));
      expect(c.tiers[ClaudeTier.premium]?.listPriceCents, 9000);
      expect(c.capacityFree, 23);
    });

    test('a first account gets the quote of its espacio', () {
      final c = ClaudeAccountsDto.fromJson({
        'seats': <Object>[],
        'can_add': true,
        'next_workspace': {
          'key': 'main',
          'name': 'MultitecUA',
          'charge_day': 28,
        },
        'first_charge': {
          'standard': {
            'amount_cents': 967,
            'days': 29,
            'anchor': '2026-12-28',
            'free_start': false,
          },
          'premium': {
            'amount_cents': 4350,
            'days': 29,
            'anchor': '2026-12-28',
            'free_start': false,
          },
        },
      }).toDomain();
      expect(c.isEmpty, isTrue);
      expect(c.nextWorkspace?.chargeDay, 28);
      expect(c.firstCharge[ClaudeTier.premium]?.amountCents, 4350);
      expect(c.firstCharge[ClaudeTier.standard]?.amountCents, 967);
    });

    test('garbage never throws', () {
      final c = ClaudeAccountsDto.fromJson({
        'seats': 'x',
        'upcoming': 3,
      }).toDomain();
      expect(c.isEmpty, isTrue);
      expect(c.monthTotalCents, 0);
    });
  });

  test('demo first charges follow claude-seats first_charge_plan', () {
    final today = DateTime(2026, 11, 29);
    expect(DemoClaudeAccounts.firstCharge(4500, today, 28).amountCents, 4350);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 28).amountCents, 967);
    expect(DemoClaudeAccounts.firstCharge(4500, today, 26).amountCents, 4050);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 26).amountCents, 900);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 26).days, 27);
  });

  group('/me photo (S-10)', () {
    test('only the same-origin photo path is accepted', () {
      final ok = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': '/api/v1/me/photo?v=3f9a', 'has_photo': true},
      }).toDomain();
      expect(ok.photoUrl, '/api/v1/me/photo?v=3f9a');
      final evil = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': 'https://evil.example/x.jpg', 'has_photo': true},
      }).toDomain();
      expect(evil.photoUrl, isNull);
      final none = MeDto.fromJson({
        'role': 'socio',
        'photo': {'url': null, 'has_photo': false},
      }).toDomain();
      expect(none.photoUrl, isNull);
      expect(none.changePhotoUrl, 'https://myaccount.google.com/personal-info');
    });

    test('the phone uses its own Google photo', () {
      final p = MeDto.fromJson({
        'role': 'socio',
      }).toDomain(devicePhoto: 'https://lh3.googleusercontent.com/a/x');
      expect(p.photoUrl, 'https://lh3.googleusercontent.com/a/x');
    });
  });

  group('MtSwitch (S-4)', () {
    for (final on in [false, true]) {
      testWidgets(
        'thumb keeps 5 px clear on every side, ${on ? 'on' : 'off'}',
        (tester) async {
          await tester.pumpMt(
            Center(
              child: MtSwitch(value: on, onChanged: (_) {}, label: 'Avisos'),
            ),
          );
          await tester.pumpAndSettle();
          final track = tester.getRect(
            find.byKey(const ValueKey('mt-switch-track')),
          );
          final thumb = tester.getRect(
            find.byKey(const ValueKey('mt-switch-thumb')),
          );
          expect(track.size, const Size(52, 32));
          expect(thumb.size, const Size(24, 22));
          expect(thumb.left - track.left, on ? 23 : 5);
          expect(track.right - thumb.right, on ? 5 : 23);
          expect(thumb.top - track.top, 5);
          expect(track.bottom - thumb.bottom, 5);
          final size = tester.getSize(find.byType(MtSwitch));
          expect(size.width >= 60 && size.height >= 48, isTrue);
        },
      );
    }

    testWidgets('says its state to a screen reader and toggles', (
      tester,
    ) async {
      var v = false;
      await tester.pumpMt(
        StatefulBuilder(
          builder: (context, set) => Center(
            child: MtSwitch(
              value: v,
              onChanged: (x) => set(() => v = x),
              label: 'Avisos de Claude',
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(MtSwitch)),
        matchesSemantics(
          label: 'Avisos de Claude',
          hasToggledState: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await tester.tap(find.byType(MtSwitch));
      await tester.pumpAndSettle();
      expect(v, isTrue);
    });
  });

  group('MtAvatar (S-10)', () {
    testWidgets('no photo is a silhouette, never an initial', (tester) async {
      await tester.pumpMt(
        Center(
          child: MtAvatar(semanticLabel: 'Tu perfil: Lucía', onTap: () {}),
        ),
      );
      expect(
        find.byKey(const ValueKey('mt-avatar-silhouette')),
        findsOneWidget,
      );
      expect(find.text('L'), findsNothing);
      // Audit D2 N2: a 40x44 hexagon with a 48x48 target.
      final size = tester.getSize(find.byType(MtAvatar));
      expect(size.width >= 48 && size.height >= 48, isTrue);
    });
  });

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

  testWidgets('one account but no espacio left: no "one in each" claim', (
    tester,
  ) async {
    final one = DemoClaudeAccounts(
      DemoClaude.premium,
    ).build(testNow).toDomain();
    final blocked = ClaudeAccounts(
      accounts: one.accounts,
      monthTotalCents: one.monthTotalCents,
      upcoming: one.upcoming,
      addBlocked: ClaudeAddBlocked.allWorkspacesTaken,
    );
    await tester.pumpMt(
      SingleChildScrollView(
        child: ClaudeBand(claude: blocked, nav: ClaudeNav.none()),
      ),
    );
    expect(find.text('Añadir cuenta'), findsNothing);
    expect(find.textContaining('Ya estás en todos los espacios'), findsOne);
    expect(
      find.textContaining('Tienes una cuenta en cada espacio'),
      findsNothing,
    );
  });

  group('Claude manage', () {
    Future<TestKit> pumpManage(WidgetTester tester, DemoClaude kind) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = kind;
      await kit.subscriptions.load();
      await tester.pumpMt(
        ClaudeAccountsEffects(
          child: ClaudeManageScreen(onAdd: () {}, onChoose: () {}),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: kit.claudeAccounts()),
        ],
      );
      return kit;
    }

    testWidgets('one card per account, each with its actions', (tester) async {
      await pumpManage(tester, DemoClaude.two);
      expect(find.text('2 cuentas de Claude'), findsOneWidget);
      // Each card carries its own actions (the list builds lazily, so each
      // card is checked where it is).
      await tester.scrollTo(find.text('Tarjeta y recibos').first);
      expect(find.text('Tarjeta y recibos'), findsWidgets);
      await tester.scrollTo(find.textContaining('Multitecua-Teams, cobra'));
      await tester.scrollTo(find.text('Cancelar esta cuenta').last);
      expect(find.text('Cancelar esta cuenta'), findsWidgets);
    });

    testWidgets('upgrade advice only for a member with an Estándar (N1)', (
      tester,
    ) async {
      await pumpManage(tester, DemoClaude.requested);
      expect(find.text('Tu cuenta de Claude'), findsOneWidget);
      await tester.scrollTo(find.text('SOLICITADA'));
      expect(find.text('SOLICITADA'), findsOneWidget);
      await tester.scrollTo(find.textContaining('suscripción distinta'));
      expect(find.textContaining('Para pasar de Estándar'), findsNothing);
    });

    testWidgets('cancelling one account touches only that one', (tester) async {
      final kit = await pumpManage(tester, DemoClaude.two);
      await tester.scrollTo(find.text('Cancelar esta cuenta').last);
      await tester.tap(find.text('Cancelar esta cuenta').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancelar esta cuenta'));
      await tester.pumpAndSettle();
      final c = kit.subscriptions.state.claude!;
      expect(c.byId('sub_demoE2')!.isCancelling, isTrue);
      expect(c.byId('sub_demoP1')!.isCancelling, isFalse);
    });
  });

  group('Servicios v2 (S-5)', () {
    Future<void> pumpServices(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = ServicesCubit(
        services: DemoServicesRepository(testClock),
        links: DemoLinksRepository(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(cubit.close);
      await cubit.load();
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
    }

    testWidgets('grouped, in Spanish, no Cloud, no board for a member', (
      tester,
    ) async {
      await pumpServices(tester, DemoScenario.active);
      expect(find.text('TUS SUSCRIPCIONES'), findsOneWidget);
      expect(find.text('SERVICIOS MULTITEC'), findsOneWidget);
      await tester.scrollTo(find.text('El chat de la asociación'));
      expect(find.text('El chat de la asociación'), findsOneWidget);
      expect(find.text("The association's chat"), findsNothing);
      expect(find.text('Cloud'), findsNothing);
      expect(find.text('JUNTA'), findsNothing);
      expect(find.text('Claude: vista de junta'), findsNothing);
    });

    testWidgets('the board sees its group last', (tester) async {
      await pumpServices(tester, DemoScenario.junta);
      await tester.scrollTo(find.text('Claude: vista de junta'));
      expect(find.text('JUNTA'), findsOneWidget);
    });

    testWidgets('a chip filters the long sections', (tester) async {
      await pumpServices(tester, DemoScenario.active);
      await tester.tap(find.text('Google'));
      await tester.pump();
      expect(find.text('Minecraft'), findsNothing);
      expect(find.text('Correo'), findsOneWidget);
    });
  });

  group('per-account actions over HTTP', () {
    late _Api api;
    late SubscriptionsRepositoryImpl repo;
    setUp(() {
      api = _Api();
      repo = httpSubscriptionsRepository(api, testClock);
    });

    test('cancel goes to that account only', () async {
      when(
        () => api.post<dynamic>(
          '/v1/claude/seats/sub_B2/cancel',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          data: {'action': 'done', 'access_until': '2026-12-25'},
          statusCode: 200,
          requestOptions: RequestOptions(),
        ),
      );
      final r = await repo.cancelClaudeAccount('sub_B2');
      expect(r.isSuccess(), isTrue);
    });

    test('a bad id never reaches the network', () async {
      for (final id in ['sub_../x', '../me', 'sub_A1/../../junta', '']) {
        final r = await repo.cancelClaudeAccount(id);
        expect(r.isError(), isTrue, reason: id);
      }
      verifyNever(
        () => api.post<dynamic>(
          any(),
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      );
    });

    test('checkout must be https', () async {
      when(
        () => api.post<dynamic>(
          '/v1/claude/seats',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          data: {'checkout_url': 'javascript:alert(1)'},
          statusCode: 200,
          requestOptions: RequestOptions(),
        ),
      );
      final r = await repo.addClaudeAccount(ClaudeTier.standard);
      expect(r.isError(), isTrue);
    });
  });
}

class _Api extends Mock implements NetworkService {}
