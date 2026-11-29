// DK2: the desktop layout system (docs/redesign/mockups-desktop/DESKTOP.md).
// Every test runs at a phone width and at desktop widths: the phone must keep
// its layout, the desktop must get the new one.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/repositories/demo_announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../helpers/pump_mt.dart';

void _size(WidgetTester tester, double w, double h) {
  tester.view
    ..physicalSize = Size(w, h)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget home) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: themeLight,
    home: home,
  ),
);

void main() {
  group('breakpoints', () {
    test('one helper decides the size class', () {
      expect(mtSizeFor(390), MtSize.phone);
      expect(mtSizeFor(599), MtSize.phone);
      expect(mtSizeFor(600), MtSize.tablet);
      expect(mtSizeFor(1023), MtSize.tablet);
      expect(mtSizeFor(1024), MtSize.desktopS);
      expect(mtSizeFor(1279), MtSize.desktopS);
      expect(mtSizeFor(1280), MtSize.desktopM);
      expect(mtSizeFor(1599), MtSize.desktopM);
      expect(mtSizeFor(1600), MtSize.desktopL);
      expect(mtSizeFor(2560), MtSize.desktopL);
    });

    test('the 12-column grid adds up: 7 + 5 and 3 x 4 fill 1128', () {
      expect(mtSpanWidth(1128, 12), closeTo(1128, 0.01));
      expect(mtSpanWidth(1128, 1), closeTo(72, 0.01));
      expect(mtSpanWidth(1128, 8), closeTo(MtLayout.readingWidth, 0.01));
      expect(
        mtSpanWidth(1128, 7) + 24 + mtSpanWidth(1128, 5),
        closeTo(1128, 0.01),
      );
    });
  });

  group('MtBtn (DK1-7)', () {
    Future<Size> btnSize(WidgetTester tester, double width) async {
      _size(tester, width, 800);
      await _pump(
        tester,
        Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MtBtn(label: 'Gestionar cuota', onPressed: () {}, expand: true),
            ],
          ),
        ),
      );
      return tester.getSize(find.byType(Material).last);
    }

    testWidgets('phone: full width', (tester) async {
      expect((await btnSize(tester, 390)).width, 390);
    });

    for (final w in [1024.0, 1280.0, 1920.0]) {
      testWidgets('desktop $w: intrinsic, 160 to 360', (tester) async {
        final s = await btnSize(tester, w);
        expect(s.width, greaterThanOrEqualTo(160));
        expect(s.width, lessThanOrEqualTo(360));
      });
    }
  });

  group('MtDesktopPage (DK1-1, DK1-2, DK1-6)', () {
    for (final w in [1024.0, 1280.0, 1440.0, 1920.0, 2560.0]) {
      testWidgets('column centred right of the rail at $w', (tester) async {
        _size(tester, w, 900);
        const key = Key('column');
        await _pump(
          tester,
          Scaffold(
            body: Row(
              children: [
                const SizedBox(width: MtLayout.railWidth),
                Expanded(
                  child: MtDesktopPage(
                    head: const MtPageHead(title: 'Planes', lede: 'Lede'),
                    body: Container(key: key, height: 2000),
                  ),
                ),
              ],
            ),
          ),
        );
        final r = tester.getRect(find.byKey(key));
        final left = r.left - MtLayout.railWidth;
        final right = w - r.right;
        expect((left - right).abs(), lessThanOrEqualTo(1));
        expect(r.width, lessThanOrEqualTo(MtLayout.maxContent));
        expect(left, greaterThanOrEqualTo(w < 1280 ? 32 : 48));
        // The scroll view is the whole area right of the rail.
        final scroll = tester.getRect(find.byType(Scrollable).first);
        expect(scroll.left, MtLayout.railWidth);
        expect(scroll.right, w);
        // Page title: 26 below 1280, 34 from 1280 (DK1-5, DK1-18).
        final title = tester.widget<Text>(find.text('PLANES'));
        expect(title.style!.fontSize, w < 1280 ? 26 : 34);
      });
    }
  });

  group('showMtSheet (DK1-11)', () {
    Future<void> open(WidgetTester tester, double w) async {
      _size(tester, w, 900);
      await _pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMtSheet<void>(
                context,
                builder: (_) => const Text('contenido'),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('phone: a bottom sheet', (tester) async {
      await open(tester, 390);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('desktop: a centred dialog, never wider than 480', (
      tester,
    ) async {
      await open(tester, 1440);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(box.width, lessThanOrEqualTo(480));
    });
  });

  group('Planes per breakpoint (DK1-4)', () {
    setUp(() {
      locator
        ..registerSingleton<Clock>(testClock)
        ..registerSingleton<EventsRepository>(DemoEventsRepository(testClock))
        ..registerSingleton<AnnouncementsRepository>(
          DemoAnnouncementsRepository(testClock),
        );
    });
    tearDown(() async {
      await locator.unregister<Clock>();
      await locator.unregister<EventsRepository>();
      await locator.unregister<AnnouncementsRepository>();
    });

    Future<void> pumpPlanes(WidgetTester tester, double w, double h) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      _size(tester, w, h);
      await tester.pumpWidget(
        BlocProvider<SubscriptionsCubit>.value(
          value: kit.subscriptions,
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

  group('Agenda per breakpoint (DK1-8, DK1-13)', () {
    Future<void> pumpAgenda(WidgetTester tester, double w) async {
      final cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
      addTearDown(cubit.close);
      await cubit.load();
      _size(tester, w, 1000);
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

  group('Servicios per breakpoint (DK1-12)', () {
    Future<void> pumpServices(WidgetTester tester, double w) async {
      final kit = TestKit(DemoScenario.active);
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
      _size(tester, w, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider.value(value: cubit),
          ],
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: themeLight,
            home: Scaffold(
              body: ServicesScreen(
                claudeNav: ClaudeNav.none(),
                onMinecraft: () {},
                clock: testClock,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('phone 390: no grid', (tester) async {
      await pumpServices(tester, 390);
      expect(find.byType(MtGrid), findsNothing);
      expect(find.byType(MtDesktopPage), findsNothing);
    });

    testWidgets('1280: two group columns; 1440: three', (tester) async {
      await pumpServices(tester, 1280);
      final g2 = tester.getRect(find.text('GOOGLE WORKSPACE'));
      final m2 = tester.getRect(find.text('SERVICIOS MULTITEC'));
      expect(g2.top, m2.top);
      // Counts on the desktop chips.
      expect(find.text('Multitec  4'), findsOneWidget);
      await pumpServices(tester, 1440);
      final m3 = tester.getRect(find.text('SERVICIOS MULTITEC'));
      final g3 = tester.getRect(find.text('GOOGLE WORKSPACE'));
      final c3 = tester.getRect(find.text('COMUNIDAD'));
      expect(m3.top, g3.top);
      expect(g3.top, c3.top);
      expect(c3.left, greaterThan(g3.left));
    });
  });
}
