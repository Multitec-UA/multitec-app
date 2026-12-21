import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda/event_card.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

import '../../../../helpers/fixed_events.dart';
import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

void main() {
  group('Agenda per breakpoint', () {
    Future<void> pumpAgenda(WidgetTester tester, double w) async {
      final cubit = agendaCubitOn(DemoEventsRepo(testClock));
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, w, 1000);
      await tester.pumpWidget(
        BlocProvider<AgendaCubit>.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: themeLight,
            home: Scaffold(
              body: AgendaScreen(onOpenEvent: (_) {}, clock: testClock),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('phone 390: cards and the old filter bar', (tester) async {
      await pumpAgenda(tester, 390);
      expect(find.byType(EventCard), findsWidgets);
      expect(find.byType(EventRow), findsNothing);
      expect(find.byType(MtFilterBar<dynamic>), findsNothing);
      expect(find.byType(MtDesktopPage), findsNothing);
    });

    for (final w in [1280.0, 1920.0]) {
      testWidgets('desktop $w: list 5 + detail 7, v2 chips', (tester) async {
        await pumpAgenda(tester, w);
        expect(find.byType(EventCard), findsNothing);
        expect(find.byType(EventRow), findsWidgets);
        expect(find.byType(EventDetailPanel), findsOneWidget);
        final list = tester.getRect(find.byType(EventRow).first);
        final panel = tester.getRect(find.byType(EventDetailPanel));
        expect(panel.left, greaterThan(list.right));
        expect(panel.width, greaterThan(list.width));
        // No photo banner as wide as the window: the photo is 16:9, max 360.
        final photo = tester.getRect(
          find
              .descendant(
                of: find.byType(EventDetailPanel),
                matching: find.byType(AspectRatio),
              )
              .first,
        );
        expect(photo.height, lessThanOrEqualTo(360));
        // Picking a row shows that event on the right.
        await tester.tap(find.byType(EventRow).at(1));
        await tester.pumpAndSettle();
        final rows = tester.widgetList<EventRow>(find.byType(EventRow));
        expect(rows.elementAt(1).selected, isTrue);
      });
    }
  });

  group('Agenda', () {
    Future<AgendaCubit> pumpAgenda(
      WidgetTester tester,
      double w, {
      String? selectedId,
      void Function(String)? onSelect,
    }) async {
      final cubit = agendaCubitOn(DemoEventsRepo(testClock));
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, w, 1000);
      await tester.pumpWidget(
        BlocProvider<AgendaCubit>.value(
          value: cubit,
          child: app(
            Scaffold(
              body: AgendaScreen(
                onOpenEvent: (_) {},
                clock: testClock,
                selectedId: selectedId,
                onSelect: onSelect,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return cubit;
    }

    // R4-desktop 3, R4-design 1.
    testWidgets('1024: 6 / 6, no tag, whole words, chips under the head', (
      tester,
    ) async {
      await pumpAgenda(tester, 1024);
      final grid = tester.getRect(find.byType(MtGrid));
      final first = tester.getRect(find.byType(EventRow).first);
      // The row sits inside the card's 1 px border on each side.
      expect(first.width, closeTo(mtSpanWidth(grid.width, 6) - 2, 1));
      for (final e in tester.widgetList<EventRow>(find.byType(EventRow))) {
        final title = find.descendant(
          of: find.byWidget(e),
          matching: find.text(e.event.title),
        );
        final p = tester.renderObject<RenderParagraph>(title);
        // No word is wider than its line, so no word breaks in the middle.
        for (final word in e.event.title.split(' ')) {
          final tp = TextPainter(
            text: TextSpan(text: word, style: p.text.style),
            textDirection: TextDirection.ltr,
          )..layout();
          expect(tp.width, lessThanOrEqualTo(p.size.width), reason: word);
          tp.dispose();
        }
        final tag = categoryLabel(
          tester.element(title),
          e.event.category,
        ).toUpperCase();
        expect(
          find.descendant(of: find.byWidget(e), matching: find.text(tag)),
          findsNothing,
        );
      }
      final lede = tester.getRect(
        find.text('Eventos, talleres y quedadas de Multitec.'),
      );
      final chips = tester.getRect(find.byType(MtChips<EventCategory?>));
      expect(chips.top, greaterThan(lede.bottom));
    });

    testWidgets('1280: 5 / 7, chips beside the head', (tester) async {
      await pumpAgenda(tester, 1280);
      final grid = tester.getRect(find.byType(MtGrid));
      final first = tester.getRect(find.byType(EventRow).first);
      expect(first.width, closeTo(mtSpanWidth(grid.width, 5) - 2, 1));
    });

    // R4-functional 3.
    testWidgets('a filter that hides the event in the address moves it', (
      tester,
    ) async {
      final picked = <String>[];
      final all = (await DemoEventsRepo(
        testClock,
      ).getEvents()).tryGetSuccess()!;
      final notWorkshop = all.firstWhere(
        (e) => e.category != EventCategory.workshop,
      );
      expect(all.any((e) => e.category == EventCategory.workshop), isTrue);
      final cubit = await pumpAgenda(
        tester,
        1440,
        selectedId: notWorkshop.id,
        onSelect: picked.add,
      );
      expect(picked, isEmpty);
      cubit.setFilter(EventCategory.workshop);
      await tester.pumpAndSettle();
      final shown = tester.widget<EventDetailPanel>(
        find.byType(EventDetailPanel),
      );
      expect(shown.event.category, EventCategory.workshop);
      expect(picked, [shown.event.id]);
    });

    // R4-desktop 5.
    testWidgets('desktop RSVP is an MtBtn 44 tall; the phone keeps its own', (
      tester,
    ) async {
      final e = MtEvent(
        id: 'x',
        title: 'Taller',
        startsAt: testNow.add(const Duration(days: 3)),
        category: EventCategory.workshop,
        signupUrl: Uri.parse('https://example.invalid/e'),
      );
      Future<void> pump(double w) async {
        size(tester, w, 800);
        await tester.pumpWidget(
          app(
            Scaffold(
              body: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EventRsvpButton(
                    event: e,
                    onToggle: () {},
                    onExternal: (_) {},
                  ),
                ],
              ),
            ),
          ),
        );
      }

      await pump(1280);
      expect(find.byType(OutlinedButton), findsNothing);
      final m = find.descendant(
        of: find.byType(MtBtn),
        matching: find.byType(Material),
      );
      expect(tester.getSize(m.first).height, 44);
      await pump(390);
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(MtBtn), findsNothing);
    });

    // R4-desktop 4.
    testWidgets('event page on a desktop: the detail card, the name once', (
      tester,
    ) async {
      final cubit = agendaCubitOn(DemoEventsRepo(testClock));
      addTearDown(cubit.close);
      await cubit.load();
      final e = cubit.state.visible.first;
      size(tester, 1280, 1200);
      await tester.pumpWidget(
        BlocProvider<AgendaCubit>.value(
          value: cubit,
          child: app(EventDetailScreen(eventId: e.id)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EventPhoto), findsNothing);
      expect(find.byType(EventDetailPanel), findsOneWidget);
      expect(find.text(e.title.toUpperCase()), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
    });
  });
  // R5-functional 1: Back / Forward on the desktop Agenda moved the address
  // and not the pane.
  group('Agenda: the address wins', () {
    late AgendaCubit cubit;
    late List<MtEvent> all;
    final selects = <String>[];
    final redirects = <String>[];

    setUp(() {
      selects.clear();
      redirects.clear();
    });

    Future<void> pump(WidgetTester tester, String? selectedId) async {
      await tester.pumpWidget(
        BlocProvider<AgendaCubit>.value(
          value: cubit,
          child: app(
            Scaffold(
              body: AgendaScreen(
                onOpenEvent: (_) {},
                clock: testClock,
                selectedId: selectedId,
                onSelect: selects.add,
                onRedirect: redirects.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    String shown(WidgetTester tester) =>
        tester.widget<EventDetailPanel>(find.byType(EventDetailPanel)).event.id;

    Future<void> start(WidgetTester tester) async {
      cubit = agendaCubitOn(DemoEventsRepo(testClock));
      addTearDown(cubit.close);
      await cubit.load();
      all = cubit.state.events;
      size(tester, 1440, 1000);
    }

    testWidgets('tap b, then Back to a: the pane shows a', (tester) async {
      await start(tester);
      final rows = all.where((e) => !e.startsAt.isBefore(testNow)).toList();
      final a = rows[0];
      final b = rows[1];
      await pump(tester, a.id);
      expect(shown(tester), a.id);
      await tester.tap(
        find.descendant(
          of: find.byType(EventRow),
          matching: find.text(b.title),
        ),
      );
      await tester.pumpAndSettle();
      expect(selects, [b.id]);
      // The router follows the tap with ?e=b, then Back brings ?e=a.
      await pump(tester, b.id);
      expect(shown(tester), b.id);
      await pump(tester, a.id);
      expect(shown(tester), a.id);
      // Back to /agenda with no event: the first upcoming one.
      await pump(tester, null);
      expect(shown(tester), a.id);
      expect(redirects, isEmpty);
    });

    testWidgets('Back to an event the filter hides: the filter resets', (
      tester,
    ) async {
      await start(tester);
      final a = all.firstWhere((e) => e.category != EventCategory.workshop);
      await pump(tester, a.id);
      cubit.setFilter(EventCategory.workshop);
      await tester.pumpAndSettle();
      // The correction replaces the history entry: onRedirect, not onSelect.
      final w = shown(tester);
      expect(all.firstWhere((e) => e.id == w).category, EventCategory.workshop);
      expect(redirects, [w]);
      expect(selects, isEmpty);
      await pump(tester, w);
      // Back: the address names a again. It is not rewritten forward.
      await pump(tester, a.id);
      expect(shown(tester), a.id);
      expect(cubit.state.filter, isNull);
      expect(redirects, [w]);
      expect(selects, isEmpty);
    });
  });

  // R5-desktop 4: selecting a row moved its text 2 px.
  testWidgets('Agenda: the selected row does not move its text', (
    tester,
  ) async {
    final cubit = agendaCubitOn(DemoEventsRepo(testClock));
    addTearDown(cubit.close);
    await cubit.load();
    size(tester, 1440, 1000);
    await tester.pumpWidget(
      BlocProvider<AgendaCubit>.value(
        value: cubit,
        child: app(
          Scaffold(
            body: AgendaScreen(onOpenEvent: (_) {}, clock: testClock),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rows = tester.widgetList<EventRow>(find.byType(EventRow)).toList();
    expect(rows.where((r) => r.selected), hasLength(1));
    Offset inset(EventRow r) {
      final row = tester.getRect(find.byWidget(r));
      final t = tester.getRect(
        find.descendant(
          of: find.byWidget(r),
          matching: find.text(r.event.title),
        ),
      );
      return t.topLeft - row.topLeft;
    }

    final sel = inset(rows.firstWhere((r) => r.selected));
    for (final r in rows.where((r) => !r.selected)) {
      expect(inset(r), sel, reason: r.event.id);
    }
  });
  group('Agenda', () {
    late AgendaCubit cubit;
    setUp(() async {
      cubit = agendaCubitOn(DemoEventsRepo(testClock));
      await cubit.load();
    });
    tearDown(() => cubit.close());

    Future<void> pumpAgenda(WidgetTester tester, {String? opened}) =>
        tester.pumpMt(
          Scaffold(
            body: AgendaScreen(onOpenEvent: (_) {}, clock: testClock),
          ),
          providers: [BlocProvider.value(value: cubit)],
        );

    testWidgets('lists the events with tags on a plate and one action each', (
      tester,
    ) async {
      await pumpAgenda(tester);
      expect(find.text('TALLER'), findsWidgets);
      expect(find.text('Apuntado'), findsOneWidget);
      expect(find.text('Apuntarme'), findsWidgets);
    });

    testWidgets('a filter keeps only its category', (tester) async {
      await pumpAgenda(tester);
      await tester.tap(find.text('Charlas'));
      await tester.pump();
      expect(
        cubit.state.visible.every((e) => e.category == EventCategory.talk),
        isTrue,
      );
      expect(find.text('IA APLICADA: CASOS REALES EN LA EPS'), findsOneWidget);
      expect(find.text('TALLER DE FLUTTER PARA PRINCIPIANTES'), findsNothing);
    });

    testWidgets('RSVP toggles through the repository', (tester) async {
      await pumpAgenda(tester);
      final before = cubit.state.byId('ev-ia')!;
      expect(before.attending, isFalse);
      await cubit.toggleAttending('ev-ia');
      expect(cubit.state.byId('ev-ia')!.attending, isTrue);
      expect(
        cubit.state.byId('ev-ia')!.attendeesCount,
        before.attendeesCount! + 1,
      );
      await cubit.toggleAttending('ev-ia');
      expect(cubit.state.byId('ev-ia')!.attending, isFalse);
    });

    testWidgets('an event with an external sign-up says so', (tester) async {
      await pumpAgenda(tester);
      await tester.scrollTo(find.text('Inscribirme en Eventbrite'));
      expect(find.text('Inscribirme en Eventbrite'), findsOneWidget);
    });

    testWidgets('event detail has RSVP and add to calendar', (tester) async {
      await tester.pumpMt(
        const EventDetailScreen(eventId: 'ev-ia'),
        providers: [BlocProvider.value(value: cubit)],
      );
      expect(find.text('Añadir al calendario'), findsOneWidget);
      expect(find.text('Apuntarme'), findsOneWidget);
      expect(find.textContaining('Salón de actos'), findsOneWidget);
    });

    test('calendar url is a Google template with title, dates and place', () {
      final e = cubit.state.byId('ev-ia')!;
      final u = googleCalendarUrl(e);
      expect(u.host, 'calendar.google.com');
      expect(u.queryParameters['action'], 'TEMPLATE');
      expect(u.queryParameters['text'], e.title);
      expect(u.queryParameters['location'], 'Salón de actos');
      expect(
        u.queryParameters['dates'],
        matches(r'^\d{8}T\d{6}Z/\d{8}T\d{6}Z$'),
      );
    });
  });
  group('events', () {
    testWidgets('Agenda: upcoming first, past muted at the end, no 00:00', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 29, 10);
      final cubit = agendaCubitOn(
        FixedEventsRepo([
          testEvent('past', DateTime(2026, 11, 13, 18)),
          testEvent('allday', DateTime(2026, 12, 6), allDay: true),
          testEvent('soon', DateTime(2026, 12, 2, 18, 30)),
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
  });
}
