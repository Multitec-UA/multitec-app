// Audit round 1 (R1-design, R1-functional): one test per app-side fix.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/router/app_router.dart'
    show normalizeLocation;
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/events/data/repositories/http_events_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_seat_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/http_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/request_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/fee_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_cancel_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../helpers/pump_mt.dart';
import '../subscriptions/data/failing_repository.dart';

class _Events implements EventsRepository {
  _Events(this.events);
  final List<MtEvent> events;

  @override
  Future<Result<List<MtEvent>, Failure>> getEvents() async => Success(events);

  @override
  Future<Result<MtEvent, Failure>> setAttending(
    String eventId, {
    required bool attending,
  }) async => const Error(AppFailure(code: 'not_available'));
}

class _FailingNotices implements NotificationsRepository {
  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      const Error(NetworkFailure(code: 'network_error'));

  @override
  Future<Result<Unit, Failure>> markAllRead() async =>
      const Error(NetworkFailure(code: 'network_error'));
}

MtEvent _ev(String id, DateTime start, {DateTime? end, bool allDay = false}) =>
    MtEvent(
      id: id,
      title: 'Evento $id',
      startsAt: start,
      endsAt: end,
      allDay: allDay,
      category: EventCategory.talk,
    );

void main() {
  group('events (D3, D4, D10, F1, F8, F13)', () {
    test('a date-only event is all day, with or without the server flag', () {
      final flagged = HttpEventsRepository.fromJson({
        'id': 'a',
        'title': 'A',
        'starts_at': '2026-11-26T00:00',
        'ends_at': '2026-12-03T23:59',
        'all_day': true,
      });
      final dateOnly = HttpEventsRepository.fromJson({
        'id': 'b',
        'title': 'B',
        'starts_at': '2026-10-06',
      });
      // Older servers: midnight start and midnight end (inclusive day).
      final oldShape = HttpEventsRepository.fromJson({
        'id': 'c',
        'title': 'C',
        'starts_at': '2026-11-26T00:00',
        'ends_at': '2026-12-03T00:00',
      });
      final timed = HttpEventsRepository.fromJson({
        'id': 'd',
        'title': 'D',
        'starts_at': '2026-12-02T18:30',
        'all_day': false,
      });
      expect(flagged.allDay, isTrue);
      expect(dateOnly.allDay, isTrue);
      expect(oldShape.allDay, isTrue);
      expect(timed.allDay, isFalse);
      expect(eventTime(timed), '18:30');
      expect(eventTime(flagged), '');
    });

    test('a multi-day event is still on during its last day', () {
      final e = _ev(
        'h',
        DateTime(2026, 11, 26),
        end: DateTime(2026, 12, 3),
        allDay: true,
      );
      expect(e.isPast(DateTime(2026, 12, 3, 20)), isFalse);
      expect(e.isPast(DateTime(2026, 12, 4, 0, 1)), isTrue);
    });

    test('unknown attendees stay unknown (null), not "nobody"', () {
      final e = HttpEventsRepository.fromJson({
        'id': 'a',
        'title': 'A',
        'starts_at': '2026-12-02T18:30',
        'attendees_count': null,
      });
      expect(e.attendeesCount, isNull);
    });

    test('calendar link of an all-day event uses dates, end exclusive', () {
      final e = _ev(
        'h',
        DateTime(2026, 11, 26),
        end: DateTime(2026, 12, 3),
        allDay: true,
      );
      expect(
        googleCalendarUrl(e).queryParameters['dates'],
        '20261126/20261204',
      );
    });

    testWidgets('Agenda: upcoming first, past muted at the end, no 00:00', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 29, 10);
      final cubit = AgendaCubit(
        _Events([
          _ev('past', DateTime(2026, 11, 13, 18)),
          _ev('allday', DateTime(2026, 12, 6), allDay: true),
          _ev('soon', DateTime(2026, 12, 2, 18, 30)),
        ]),
        () => now,
      );
      addTearDown(cubit.close);
      await tester.pumpMt(
        Scaffold(
          body: AgendaScreen(onOpenEvent: (_) {}, clock: () => now),
        ),
        providers: [BlocProvider<AgendaCubit>.value(value: cubit)],
      );
      await tester.pumpAndSettle();
      final soon = tester.getTopLeft(find.text('EVENTO SOON')).dy;
      final allDay = tester.getTopLeft(find.text('EVENTO ALLDAY')).dy;
      expect(soon, lessThan(allDay));
      expect(find.textContaining('00:00'), findsNothing);
      await tester.scrollTo(find.text('Evento past'));
      expect(find.text('YA PASARON'), findsOneWidget);
      // The past event is a muted row, not a card with an action.
      expect(find.text('EVENTO PAST'), findsNothing);
    });

    testWidgets('event detail hides the attendees line when unknown', (
      tester,
    ) async {
      final cubit = AgendaCubit(
        _Events([_ev('x', DateTime(2026, 12, 6), allDay: true)]),
        testClock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const EventDetailScreen(eventId: 'x'),
        providers: [BlocProvider<AgendaCubit>.value(value: cubit)],
      );
      expect(find.textContaining('apuntad'), findsNothing);
      expect(find.textContaining('00:00'), findsNothing);
    });
  });

  group('router (D8, F14, brief)', () {
    test('path aliases, trailing slash and old hash links', () {
      expect(normalizeLocation(Uri.parse('/')), '/planes');
      expect(normalizeLocation(Uri.parse('/fee/manage')), '/fee');
      expect(normalizeLocation(Uri.parse('/seat/cancel/')), '/seat/cancel');
      expect(normalizeLocation(Uri.parse('/agenda')), isNull);
      expect(
        normalizeLocation(Uri.parse('/'), legacyHash: '/seat/cancel'),
        '/seat/cancel',
      );
    });
  });

  group('Stripe redirect answers (brief)', () {
    test('redirectOf reads {action: redirect, url}', () {
      expect(
        HttpSubscriptionsRepository.redirectOf({
          'action': 'redirect',
          'url': 'https://billing.stripe.com/p/session/x',
        })?.host,
        'billing.stripe.com',
      );
      expect(
        HttpSubscriptionsRepository.redirectOf({'action': 'done'}),
        isNull,
      );
      expect(HttpSubscriptionsRepository.redirectOf(null), isNull);
      expect(
        () => HttpSubscriptionsRepository.redirectOf({
          'action': 'redirect',
          'url': 'http://evil.example',
        }),
        throwsFormatException,
      );
    });

    testWidgets('fee cancel finished in Stripe says so on the done screen', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final repo = FailingRepository(inner: kit.repo)
        ..cancelUri = Uri.parse('https://billing.stripe.com/p/session/x');
      final cubit = CancellationCubit(
        PreviewCancellationUseCase(repo),
        CancelMembershipUseCase(repo),
        ResumeMembershipUseCase(repo),
      );
      addTearDown(cubit.close);
      await cubit.loadPreview();
      await tester.pumpMt(
        CancelFeeScreen(onDone: () {}, initialStep: 1),
        providers: [
          BlocProvider<CancellationCubit>.value(value: cubit),
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
        ],
      );
      await cubit.confirm();
      await tester.pumpAndSettle();
      expect(cubit.state.phase, CancellationPhase.redirect);
      expect(find.text('Termina en Stripe'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Abrir Stripe'), findsOneWidget);
      expect(
        find.textContaining('tu cuota se sigue renovando'),
        findsOneWidget,
      );
    });

    test('a resume answered with a Stripe page is finished there', () async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final repo = FailingRepository(inner: kit.repo)
        ..cancelUri = null
        ..resumeUri = Uri.parse('https://billing.stripe.com/p/session/y');
      final seat = ClaudeSeatCubit(
        getSeat: GetClaudeSeatUseCase(repo),
        requestSeat: RequestClaudeSeatUseCase(repo),
        cancelSeat: CancelClaudeSeatUseCase(repo),
        resumeSeat: ResumeClaudeSeatUseCase(repo),
      );
      addTearDown(seat.close);
      await seat.load();
      await seat.resume();
      expect(seat.state.inStripe, SeatInStripe.resume);
      expect(seat.state.redirectUrl?.host, 'billing.stripe.com');
    });
  });

  group('seat cancel, mockups 10 and 10b (D6)', () {
    testWidgets('step 1: intro, five consequences, keep is the primary', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final seat = kit.seat();
      addTearDown(seat.close);
      await seat.load();
      await tester.pumpMt(
        SeatCancelScreen(onDone: () {}, clock: testClock),
        providers: [BlocProvider<ClaudeSeatCubit>.value(value: seat)],
      );
      expect(find.text('¿CANCELAR TU PLAZA?'), findsOneWidget);
      expect(
        find.textContaining('Tu cuota de socio no cambia'),
        findsOneWidget,
      );
      expect(find.text('No habrá más cobros.'), findsOneWidget);
      expect(find.textContaining('no se reembolsa'), findsOneWidget);
      await tester.scrollTo(find.text('Tu plaza queda libre para otro socio.'));
      expect(
        find.text('Ese día pierdes el acceso al equipo de Claude.'),
        findsOneWidget,
      );
      expect(
        find.text('Para cambiar de plan, cancela y pide el otro.'),
        findsOneWidget,
      );
      expect(
        find.text('Tu plaza queda libre para otro socio.'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, 'Mantener mi plaza'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(OutlinedButton, 'Seguir con la cancelación'),
        findsOneWidget,
      );
      await tester.tap(find.text('Seguir con la cancelación'));
      await tester.pump();
      expect(find.text('Cobros futuros'), findsOneWidget);
      expect(find.text('Claude Team Standard'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Mantener mi plaza'),
        findsOneWidget,
      );
    });
  });

  group('partial failures (D5, D7, F3, F4)', () {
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
          clock: testClock,
          showNextUp: false,
        ),
        providers: [BlocProvider<SubscriptionsCubit>.value(value: subs)],
      );
      expect(find.byType(FeeSubscriptionCard), findsOneWidget);
      expect(tester.widget<ClaudeBand>(find.byType(ClaudeBand)).failed, isTrue);
      expect(find.text('Sin plaza'), findsNothing);
    });

    test('invoices_unavailable is read from the membership payload', () {
      final dto = MembershipDto.fromJson({'invoices_unavailable': true});
      final m = dto.toDomain(
        me: MeDto.fromJson({'role': 'member'}),
        now: testNow,
      );
      expect(m.invoicesUnavailable, isTrue);
    });

    testWidgets('receipts that cannot be read are not "no payments"', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final m = kit.subscriptions.state.membership!;
      kit.subscriptions.emit(
        kit.subscriptions.state.copyWith(
          membership: m.copyWith(invoices: const [], invoicesUnavailable: true),
        ),
      );
      await tester.pumpMt(
        FeeManageScreen(
          onCancel: () {},
          onRenew: () {},
          onJoin: () {},
          clock: testClock,
        ),
        providers: [
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
        ],
      );
      await tester.scrollTo(find.textContaining('Ahora no se pueden mostrar'));
      expect(find.textContaining('Ahora no se pueden mostrar'), findsOneWidget);
      expect(
        find.text('No hay recibos en Stripe para esta cuota.'),
        findsNothing,
      );
    });

    testWidgets('Avisos: a failed load is an error card, not an empty inbox', (
      tester,
    ) async {
      final cubit = NotificationsCubit(_FailingNotices(), testClock);
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider<NotificationsCubit>.value(value: cubit)],
      );
      expect(find.text('No se ha podido cargar'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.text('No hay avisos aquí.'), findsNothing);
    });
  });

  group('seat prices from the server (F2)', () {
    test('tiers and prices maps, unknown and unavailable tiers', () {
      final seat = ClaudeSeatDto.fromJson({
        'status': 'none',
        'capacity': {'free': 100, 'total': 150},
        'tiers': {
          'standard': {
            'price_cents': 1000,
            'currency': 'EUR',
            'available': true,
          },
          'premium': {'price_cents': null, 'available': false},
        },
      }).toDomain();
      expect(seat.tierPriceCents, {ClaudeTier.standard: 1000});
      expect(seat.unavailableTiers, {ClaudeTier.premium});
      final flat = ClaudeSeatDto.fromJson({
        'status': 'none',
        'prices': {'standard': 1000, 'premium': 4500},
      }).toDomain();
      expect(flat.tierPriceCents[ClaudeTier.premium], 4500);
      expect(
        ClaudeSeatDto.fromJson({'status': 'none'}).toDomain().tierPriceCents,
        isEmpty,
      );
    });
  });

  group('desktop (D2, D13)', () {
    // Round D3 (DESIGN-V2 decision 4): from 1024 px the side rail and
    // columns take over; the centred column stays for 721 to 1023 px.
    testWidgets('a 900 px window shows one centred 600 px column', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late double seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: themeLight,
          builder: (context, child) => MtWideFrame(child: child!),
          home: Builder(
            builder: (context) {
              seen = MediaQuery.sizeOf(context).width;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      expect(seen, MtWideFrame.columnWidth);
      expect(
        tester.getSize(find.byType(Scaffold)).width,
        MtWideFrame.columnWidth,
      );
      expect(tester.getCenter(find.byType(Scaffold)).dx, 450);
    });

    testWidgets('a 1280 px window is the desktop layout, full width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late double seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: themeLight,
          builder: (context, child) => MtWideFrame(child: child!),
          home: Builder(
            builder: (context) {
              seen = MediaQuery.sizeOf(context).width;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      expect(seen, 1280);
    });

    test('the theme keeps the 44 px touch size on desktop', () {
      expect(themeLight.visualDensity, VisualDensity.standard);
      expect(themeDark.materialTapTargetSize, MaterialTapTargetSize.padded);
    });
  });
}
