import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_cancel_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_request_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

BlocProvider<SubscriptionsCubit> _subs(TestKit kit) =>
    BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions);

void main() {
  testWidgets('home renders both subscription cards', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    await tester.pumpMt(
      PlanesScreen(
        nav: PlanesNavigation.none(),
        clock: testClock,
        showNextUp: false,
      ),
      providers: [_subs(kit)],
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
        clock: () => later,
        showNextUp: false,
      ),
      providers: [_subs(kit)],
    );
    expect(
      find.textContaining('Sin conexión. Datos de hace 4 min'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('Actualizado hace 4 min'), 200);
    expect(find.text('Actualizado hace 4 min'), findsOneWidget);
  });

  group('junta tab', () {
    Future<void> pumpShell(WidgetTester tester, DemoScenario s) async {
      tester.usePhoneSurface();
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) =>
                ScaffoldWithNestedNavigation(navigationShell: shell),
            branches: [
              for (final p in ['a', 'b', 'c', 'd', 'e'])
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/$p',
                      builder: (_, _) => Center(child: Text('page-$p')),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider.value(value: notifications),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: themeLight,
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('exists for the board', (tester) async {
      await pumpShell(tester, DemoScenario.junta);
      expect(find.text('Junta'), findsOneWidget);
      for (final t in ['Planes', 'Agenda', 'Servicios', 'Yo']) {
        expect(find.text(t), findsOneWidget);
      }
    });

    testWidgets('does not exist for a member', (tester) async {
      await pumpShell(tester, DemoScenario.active);
      expect(find.text('Junta'), findsNothing);
      expect(find.text('Planes'), findsOneWidget);
    });

    testWidgets('does not exist for a visitor', (tester) async {
      await pumpShell(tester, DemoScenario.notMember);
      expect(find.text('Junta'), findsNothing);
    });
  });

  group('renew', () {
    testWidgets('shows the new date and keeps the days', (tester) async {
      final kit = TestKit(DemoScenario.expiring);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final renewal = kit.renewal();
      addTearDown(renewal.close);
      await renewal.loadQuote();
      await tester.pumpMt(
        const RenewScreen(clock: testClock),
        providers: [
          _subs(kit),
          BlocProvider<RenewalCubit>.value(value: renewal),
        ],
      );
      // Expiring in 12 days (10 Dec 2026): the new year ends 10 Dec 2027.
      expect(find.textContaining('10 dic 2027'), findsWidgets);
      expect(find.text('NO PIERDES DÍAS'), findsOneWidget);
      expect(find.textContaining('Continuar al pago'), findsOneWidget);
    });

    testWidgets('an auto-renewing fee gets "nothing to do" and no pay button', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final renewal = kit.renewal();
      addTearDown(renewal.close);
      await tester.pumpMt(
        const RenewScreen(clock: testClock),
        providers: [
          _subs(kit),
          BlocProvider<RenewalCubit>.value(value: renewal),
        ],
      );
      expect(find.text('NADA QUE HACER'), findsOneWidget);
      expect(find.textContaining('Continuar al pago'), findsNothing);
    });
  });

  testWidgets('cancelling the fee takes two steps and reaches the result', (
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
        _subs(kit),
        BlocProvider<CancellationCubit>.value(value: cancel),
      ],
    );
    expect(find.text('¿QUÉ PASA SI CANCELAS?'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('CONFIRMA LA CANCELACIÓN'), findsOneWidget);
    // Keep the fee is the filled button; cancel is the outlined one.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar cuota'));
    await tester.pumpAndSettle();
    expect(find.text('Renovación cancelada'), findsOneWidget);
    expect(find.text('Volver a Planes'), findsOneWidget);
  });

  testWidgets('cancelling the Claude seat reaches the result', (tester) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    final seat = kit.seat();
    addTearDown(seat.close);
    await seat.load();
    await tester.pumpMt(
      SeatCancelScreen(onDone: () {}, clock: testClock),
      providers: [BlocProvider<ClaudeSeatCubit>.value(value: seat)],
    );
    await tester.tap(find.text('Seguir con la cancelación'));
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar plaza'));
    await tester.pumpAndSettle();
    expect(find.text('Plaza cancelada'), findsOneWidget);
  });

  group('request a seat', () {
    Future<ClaudeSeatCubit> pumpRequest(
      WidgetTester tester, {
      required Map<ClaudeTier, int> prices,
      Set<ClaudeTier> unavailable = const {},
    }) async {
      final kit = TestKit(DemoScenario.notMember);
      addTearDown(kit.dispose);
      final seat = kit.seat();
      addTearDown(seat.close);
      await seat.load();
      // The prices are whatever the server read from Stripe.
      seat.emit(
        seat.state.copyWith(
          seat: seat.state.seat!.copyWith(
            tierPriceCents: prices,
            unavailableTiers: unavailable,
          ),
        ),
      );
      await tester.pumpMt(
        const SeatRequestScreen(clock: testClock),
        providers: [BlocProvider<ClaudeSeatCubit>.value(value: seat)],
      );
      return seat;
    }

    testWidgets(
      'prices come from the server; an unavailable tier is "Próximamente"',
      (tester) async {
        final seat = await pumpRequest(
          tester,
          prices: {ClaudeTier.standard: 1000},
          unavailable: {ClaudeTier.premium},
        );
        expect(find.text('Standard'), findsOneWidget);
        expect(find.text('Premium'), findsOneWidget);
        expect(find.text('PRÓXIMAMENTE'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('MODALIDAD STANDARD'), 100);
        expect(find.textContaining('10,00'), findsWidgets);
        // No amount on the button: claude-seats shows the first charge.
        expect(find.textContaining('Pagar'), findsNothing);
        expect(
          find.widgetWithText(FilledButton, 'Pedir plaza'),
          findsOneWidget,
        );
        await tester.tap(find.text('Premium'));
        await tester.pump();
        expect(seat.state.selectedTier.name, 'standard');
      },
    );

    testWidgets('no known price: no amount anywhere, the page shows it', (
      tester,
    ) async {
      await pumpRequest(tester, prices: const {});
      expect(find.textContaining('€'), findsNothing);
      expect(
        find.text('El precio se muestra en la página de pago antes de pagar.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Pedir plaza'), findsOneWidget);
    });
  });
}
