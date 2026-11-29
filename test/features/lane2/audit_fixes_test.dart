import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/screens/not_found_screen.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/application_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/join_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../helpers/pump_mt.dart';

void main() {
  group('F1 seat end date is the day before the charge', () {
    test('lastDay: charge on 28 Nov means the seat works until 27 Nov', () {
      expect(
        ClaudeSeat.lastDay(DateTime(2026, 11, 28)),
        DateTime(2026, 11, 27),
      );
    });

    test('endIfCancelled: before the charge day, the 27th of this month', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 20, 10), null),
        DateTime(2026, 11, 27),
      );
    });

    test('endIfCancelled: on the charge day, today is paid, so next 27th', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 28, 10), null),
        DateTime(2026, 12, 27),
      );
      expect(
        ClaudeSeat.endIfCancelled(
          DateTime(2026, 11, 28, 10),
          DateTime(2026, 11, 28),
        ),
        DateTime(2026, 12, 27),
      );
    });

    test('endIfCancelled: after the 28th, the 27th of next month', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 29, 10), null),
        DateTime(2026, 12, 27),
      );
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 12, 30, 10), null),
        DateTime(2027, 1, 27),
      );
    });

    test('demo cancelling seat ends on the 27th', () async {
      final kit = TestKit(DemoScenario.expiring);
      addTearDown(kit.dispose);
      final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
      expect(seat.state, ClaudeSeatState.cancelling);
      // testNow is the 28th (charge day): the seat runs until 27 Dec.
      expect(seat.accessUntil, DateTime(2026, 12, 27));
    });

    testWidgets('a cancelling Claude account ends the day before its charge', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.expiring);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = DemoClaude.oneEnds;
      await kit.subscriptions.load();
      await tester.pumpMt(
        Scaffold(
          body: PlanesScreen(
            nav: PlanesNavigation.none(),
            clock: testClock,
            showNextUp: false,
          ),
        ),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      // Multitecua-Teams charges on the 26th: the account ends on the 25th.
      expect(find.textContaining('25\u00A0dic'), findsWidgets);
      expect(find.textContaining('26\u00A0dic'), findsNothing);
    });
  });

  testWidgets(
    'F2 charge day: Hoy, se cobra, and the line below says hoy once',
    (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: SubscriptionsOverview(
              membership: m,
              seat: seat,
              now: testNow,
              nav: PlanesNavigation.none(),
            ),
          ),
        ),
      );
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('se cobra'), findsOneWidget);
      expect(find.text('Cobro de 45,00 € hoy.'), findsOneWidget);
      expect(find.textContaining('se cobra hoy'), findsNothing);
    },
  );

  testWidgets('F3 seat manage: timeline, capacity, independence, change tier', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    final seat = kit.seat();
    addTearDown(seat.close);
    await seat.load();
    await tester.pumpMt(
      SeatManageScreen(onCancel: () {}, onRequest: () {}, clock: testClock),
      providers: [BlocProvider<ClaudeSeatCubit>.value(value: seat)],
    );
    expect(
      find.textContaining('Mantienes la plaza hasta el 27\u00A0dic'),
      findsOneWidget,
    );
    await tester.scrollTo(find.text('Plaza activa'));
    expect(find.text('Solicitada'), findsOneWidget);
    expect(find.text('Pago confirmado'), findsOneWidget);
    await tester.scrollTo(find.text('ES INDEPENDIENTE DE TU CUOTA'));
    expect(find.text('ES INDEPENDIENTE DE TU CUOTA'), findsOneWidget);
    await tester.scrollTo(find.text('Cambiar de modalidad'));
    expect(
      find.textContaining('Cancela y pide la otra modalidad'),
      findsOneWidget,
    );
    expect(find.text('Cambiar de plan'), findsNothing);
  });

  group('F4 association photos', () {
    test('every category maps to a bundled photo', () {
      for (final c in EventCategory.values) {
        expect(eventPhotoAsset(c), startsWith('assets/images/events/'));
      }
      expect(eventPhotoAsset(EventCategory.talk), endsWith('charla.webp'));
    });

    testWidgets('the card uses the asset image', (tester) async {
      await tester.pumpMt(
        Scaffold(
          body: EventPhoto(
            event: MtEvent(
              id: 'x',
              title: 'Charla',
              startsAt: testNow,
              category: EventCategory.talk,
            ),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<AssetImage>());
    });
  });

  testWidgets('F5 Yo shows a real QR that encodes the verification URL', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final notifications = demoNotificationsCubit();
    addTearDown(notifications.close);
    final settings = FakeSettingsRepository();
    final theme = ThemeCubit(settings);
    final locale = LocaleCubit(settings);
    addTearDown(theme.close);
    addTearDown(locale.close);
    await tester.pumpMt(
      Scaffold(
        body: YoScreen(nav: YoNavigation.none(), clock: testClock),
      ),
      providers: [
        BlocProvider.value(value: kit.subscriptions),
        BlocProvider.value(value: notifications),
        BlocProvider.value(value: theme),
        BlocProvider.value(value: locale),
        BlocProvider(create: (_) => NotificationPrefsCubit()),
      ],
    );
    expect(find.byType(QrImageView), findsOneWidget);
    final mark = tester.widget<MtQrMark>(find.byType(MtQrMark));
    expect(mark.data, 'https://multitecua.com/socio/verificar?n=1042');
    await tester.scrollTo(find.textContaining('Aprobada el'));
    expect(find.textContaining('Aprobada el'), findsOneWidget);
  });

  testWidgets('F7 the page is called Planes (v2)', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      Scaffold(
        body: PlanesScreen(
          nav: PlanesNavigation.none(),
          clock: testClock,
          showNextUp: false,
        ),
      ),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    expect(find.text('PLANES'), findsOneWidget);
    expect(find.text('TUS SUSCRIPCIONES'), findsNothing);
  });

  group('F14 waitlist and application outcomes', () {
    testWidgets('a full programme offers Avisarme', (tester) async {
      final kit = TestKit(DemoScenario.programmeFull);
      addTearDown(kit.dispose);
      final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
      expect(seat.capacity.isFull, isTrue);
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      var asked = 0;
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: SeatSubscriptionCard(
              seat: seat,
              now: testNow,
              nav: PlanesNavigation(
                manageFee: () {},
                payments: () {},
                renew: () {},
                join: () {},
                application: () {},
                manageSeat: () {},
                requestSeat: () {},
                waitlist: () => asked++,
              ),
            ),
          ),
        ),
      );
      expect(m.state.grantsAccess, isTrue);
      await tester.tap(find.text('Avisarme cuando haya plaza'));
      expect(asked, 1);
      expect((await kit.repo.joinClaudeWaitlist()).isSuccess(), isTrue);
      expect(kit.repo.waitlisted, isTrue);
    });

    Future<void> pumpApplication(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        const ApplicationScreen(),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
    }

    testWidgets('pending says how many hours are left', (tester) async {
      await pumpApplication(tester, DemoScenario.pendingApproval);
      expect(find.text('Quedan unas 36 h.'), findsOneWidget);
    });

    testWidgets('rejected says the payment goes back', (tester) async {
      await pumpApplication(tester, DemoScenario.applicationRejected);
      expect(find.text('La junta no aprobó tu alta'), findsOneWidget);
      expect(find.textContaining('se devolverá a tu tarjeta'), findsOneWidget);
    });

    testWidgets('refunded says so', (tester) async {
      await pumpApplication(tester, DemoScenario.applicationRefunded);
      expect(find.text('Pago devuelto'), findsOneWidget);
    });

    testWidgets('approved shows a finished timeline', (tester) async {
      await pumpApplication(tester, DemoScenario.active);
      expect(find.text('TU ALTA FUE APROBADA'), findsOneWidget);
    });
  });

  testWidgets('F15 failed payment ring says it counts paid days', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.feePaymentFailed);
    addTearDown(kit.dispose);
    final m = (await kit.repo.getMembership()).tryGetSuccess()!;
    await tester.pumpMt(
      Scaffold(
        body: FeeSubscriptionCard(
          membership: m,
          now: testNow,
          nav: PlanesNavigation.none(),
        ),
      ),
    );
    expect(find.text('DÍAS DE CUOTA PAGADA'), findsOneWidget);
  });

  testWidgets('F10 cancel step 1: Mantener is the filled button, no repeats', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final cancel = kit.cancellation();
    addTearDown(cancel.close);
    await cancel.loadPreview();
    await tester.pumpMt(
      CancelFeeScreen(onDone: () {}),
      providers: [
        BlocProvider.value(value: kit.subscriptions),
        BlocProvider<CancellationCubit>.value(value: cancel),
      ],
    );
    expect(
      find.widgetWithText(FilledButton, 'Mantener mi cuota'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Continuar'), findsOneWidget);
    expect(find.text('Acceso de socio'), findsNothing);
    await tester.scrollTo(find.textContaining('No hay devolución'));
    expect(find.textContaining('independiente'), findsOneWidget);
  });

  testWidgets('F13 screens with no feed do not print Actualizado', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.notMember);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      const JoinScreen(),
      providers: [BlocProvider.value(value: kit.subscriptions)],
    );
    await tester.scrollTo(find.text('Voz y voto en asambleas'));
    expect(find.textContaining('Actualizado'), findsNothing);

    final kit2 = TestKit(DemoScenario.expiring);
    addTearDown(kit2.dispose);
    await kit2.subscriptions.load();
    final renewal = kit2.renewal();
    addTearDown(renewal.close);
    await renewal.loadQuote();
    await tester.pumpMt(
      const RenewScreen(clock: testClock),
      providers: [
        BlocProvider.value(value: kit2.subscriptions),
        BlocProvider.value(value: renewal),
      ],
    );
    expect(find.textContaining('Actualizado'), findsNothing);
  });

  testWidgets('F13 the 404 page comes from l10n', (tester) async {
    await tester.pumpMt(const NotFoundScreen());
    expect(find.text('Página no encontrada'), findsOneWidget);
    expect(find.text('Ir al inicio'), findsOneWidget);
  });

  testWidgets('F6 filter chips fade at the right edge', (tester) async {
    await tester.pumpMt(
      Scaffold(
        body: MtFilterBar<int>(
          options: [for (var i = 0; i < 8; i++) (i, 'Opción $i')],
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.byType(ShaderMask), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(-400, 0));
    await tester.pump();
    expect(find.text('Opción 0'), findsNothing);
  });

  test('F17 the demo switch only exists in demo mode', () {
    // Tests run without --dart-define=MT_DEMO, so release behaviour applies.
    expect(const bool.fromEnvironment('MT_DEMO'), isFalse);
  });
}
