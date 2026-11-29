// F8: round 4 desktop fixes (audits R4-desktop, R4-design). Each test names
// the finding it pins; where a fix could reach the phone, 390 is checked too.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/junta/data/repositories/demo_junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/me/presentation/widgets/help_sheet.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';

import '../../helpers/pump_mt.dart';

void size(WidgetTester tester, double w, double h) {
  tester.view
    ..physicalSize = Size(w, h)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app(Widget home) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: themeLight,
  home: home,
);

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final x = _lum(a);
  final y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The profile cannot load (every API call answers 503).
class _NoProfile extends DemoSubscriptionsRepository {
  _NoProfile() : super(DemoScenarioStore(), testClock);

  @override
  Future<Result<MemberProfile, Failure>> getProfile() async =>
      const Error(NetworkFailure());
}

void main() {
  // R4-desktop 1: the hovered band button had a 1.34 : 1 label.
  group('hover keeps the label readable (WCAG 4.5 : 1)', () {
    for (final b in Brightness.values) {
      test('page, ${b.name}', () {
        final c = MtColors.of(b);
        expect(contrast(c.accentHover, c.onAccent), greaterThanOrEqualTo(4.5));
      });
      test('Claude band, ${b.name}', () {
        final c = MtBandTheme.colors(b);
        expect(contrast(c.accentHover, c.onAccent), greaterThanOrEqualTo(4.5));
      });
    }
  });

  // R4-desktop 2 and 9: action rows sit at the END of the row; one button
  // keeps its own width.
  group('desktop action rows', () {
    Widget form(Widget bottom) => MtScreen(
      title: 'Cancelar cuota',
      bottom: bottom,
      children: const [SizedBox(height: 100)],
    );
    final two = MtBottomButtons(
      buttons: [
        FilledButton(onPressed: () {}, child: const Text('Mantener')),
        OutlinedButton(onPressed: () {}, child: const Text('Seguir')),
      ],
    );

    testWidgets('buttons end at the row edge, primary last', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(app(form(two)));
      final row = tester.getRect(find.byType(MtActionRow));
      final primary = tester.getRect(find.byType(FilledButton));
      final second = tester.getRect(find.byType(OutlinedButton));
      expect(primary.right, closeTo(row.right, 0.5));
      expect(second.right, lessThan(primary.left));
      expect(primary.height, 44);
      expect(second.width, greaterThanOrEqualTo(MtLayout.buttonMin));
    });

    testWidgets('one button: its own width, not 360', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(
        app(
          form(
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: () {}, child: const Text('Abrir')),
            ),
          ),
        ),
      );
      final b = tester.getRect(find.byType(FilledButton));
      expect(b.width, MtLayout.buttonMin);
      final row = tester.getRect(find.byType(MtActionRow));
      expect(b.right, closeTo(row.right, 0.5));
    });

    testWidgets('phone: unchanged, full width and stacked', (tester) async {
      size(tester, 390, 844);
      await tester.pumpWidget(app(form(two)));
      expect(find.byType(MtActionRow), findsNothing);
      expect(tester.getRect(find.byType(FilledButton)).width, 390 - 32);
    });
  });

  // R4-desktop 6: the title hangs from the top of the head.
  testWidgets('page title at the same y with or without lede and actions', (
    tester,
  ) async {
    size(tester, 1440, 900);
    Future<double> titleTop(MtPageHead head) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: MtDesktopPage(head: head, body: const SizedBox()),
          ),
        ),
      );
      return tester.getRect(find.text('AVISOS')).top;
    }

    final plain = await titleTop(const MtPageHead(title: 'Avisos'));
    final lede = await titleTop(
      const MtPageHead(title: 'Avisos', lede: 'Cobros y eventos.'),
    );
    final tall = await titleTop(
      MtPageHead(
        title: 'Avisos',
        actions: SizedBox(
          height: 120,
          child: MtBtn(label: 'Marcar', onPressed: () {}),
        ),
      ),
    );
    expect(lede, plain);
    expect(tall, plain);
  });

  // R4-desktop 13, R4-design 4: breadcrumb targets 44 tall.
  testWidgets('breadcrumb targets are 44 tall', (tester) async {
    size(tester, 1280, 800);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MtDesktopPage(
            head: MtPageHead(
              title: 'Mi cuota',
              crumbs: [
                MtCrumb('Planes', onTap: () {}),
                const MtCrumb('Mi cuota'),
              ],
              onBack: () {},
            ),
            body: const SizedBox(),
          ),
        ),
      ),
    );
    final back = tester.getSize(
      find.ancestor(
        of: find.byIcon(Icons.arrow_back),
        matching: find.byType(InkWell),
      ),
    );
    expect(back, const Size(44, 44));
    final crumb = tester.getSize(
      find.ancestor(of: find.text('Planes'), matching: find.byType(InkWell)),
    );
    expect(crumb.height, 44);
    expect(crumb.width, greaterThanOrEqualTo(44));
  });

  // R4-desktop 11: Tab finishes the left column before the right one.
  testWidgets('tab order goes column by column', (tester) async {
    size(tester, 1440, 900);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MtGrid(
            spans: const [6, 6],
            children: [
              Column(
                children: [
                  TextButton(onPressed: () {}, child: const Text('L1')),
                  const SizedBox(height: 200),
                  TextButton(onPressed: () {}, child: const Text('L2')),
                ],
              ),
              Column(
                children: [
                  const SizedBox(height: 100),
                  TextButton(onPressed: () {}, child: const Text('R1')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final order = <String>[];
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final f = FocusManager.instance.primaryFocus!.context!;
      final btn = f.findAncestorWidgetOfExactType<TextButton>()!;
      order.add((btn.child! as Text).data!);
    }
    expect(order, ['L1', 'L2', 'R1']);
  });

  // R4-desktop 12: the help dialog is 560 wide, its buttons carry no
  // leading icon (with them they needed 533 px and wrapped). The test font
  // draws every glyph 1 em wide, so one line is checked on the screenshot.
  testWidgets('help dialog: 560 wide, no leading icons', (tester) async {
    size(tester, 1280, 800);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showHelpSheet(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final dialog = tester.getRect(
      find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(dialog.width, 560);
    expect(find.byIcon(Icons.mail), findsNothing);
    expect(find.byIcon(Icons.menu_book), findsNothing);
    expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
  });

  // R4-desktop 10: no second 26 px uppercase heading under the page title.
  testWidgets('MtPageTitle: a 20 px heading on a desktop only', (tester) async {
    const screen = MtScreen(
      title: 'Renovar',
      children: [MtPageTitle('Nada que hacer')],
    );
    size(tester, 1440, 900);
    await tester.pumpWidget(app(screen));
    final t = tester.widget<Text>(find.text('Nada que hacer'));
    expect(t.style!.fontSize, MtFontSize.md);
    expect(find.text('NADA QUE HACER'), findsNothing);
    size(tester, 390, 844);
    await tester.pumpWidget(app(screen));
    expect(find.text('NADA QUE HACER'), findsOneWidget);
  });

  group('Agenda', () {
    Future<AgendaCubit> pumpAgenda(
      WidgetTester tester,
      double w, {
      String? selectedId,
      void Function(String)? onSelect,
    }) async {
      final cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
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
      final all = (await DemoEventsRepository(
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
      final cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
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

  // R4-desktop 7: the subscriptions row shares one height.
  testWidgets('Servicios: band and fee card share the row height', (
    tester,
  ) async {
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
    for (final w in [1280.0, 1920.0]) {
      size(tester, w, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider.value(value: cubit),
          ],
          child: app(
            Scaffold(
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
      final band = tester.getRect(find.byType(ClaudeServiceBand));
      final fee = tester.getRect(
        find
            .ancestor(
              of: find.text('Gestionar cuota'),
              matching: find.byType(MtBox),
            )
            .first,
      );
      expect(fee.height, closeTo(band.height, 0.5), reason: '$w');
      expect(fee.top, band.top);
    }
  });

  group('Junta', () {
    Future<void> pumpJunta(
      WidgetTester tester,
      double w,
      SubscriptionsCubit subs, {
      bool load = true,
    }) async {
      final cubit = JuntaCubit(
        DemoJuntaRepository(),
        DemoLinksRepository(),
        testClock,
      );
      addTearDown(cubit.close);
      if (load) await cubit.load();
      size(tester, w, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: subs),
          ],
          child: app(const Scaffold(body: JuntaScreen(clock: testClock))),
        ),
      );
      await tester.pumpAndSettle();
    }

    // R4-desktop 8, R4-design 2 and 3.
    testWidgets('desktop: the bar paints, the total once, the app names', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await pumpJunta(tester, 1440, kit.subscriptions);
      expect(find.text('cuentas de Claude en uso'), findsOneWidget);
      expect(find.textContaining('plazas'), findsNothing);
      final used = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == MtColors.light.accent,
      );
      expect(used, findsWidgets);
      final r = tester.getRect(used.first);
      expect(r.height, 8);
      expect(r.width, greaterThan(0));
      expect(find.text('Gestor de la web'), findsOneWidget);
      expect(find.text('CMS de la web'), findsNothing);
      expect(find.text('Cuentas libres y solicitudes'), findsOneWidget);
    });

    // R4-design 5.
    for (final w in [390.0, 1280.0]) {
      testWidgets('profile fails: "Reintentar", not a skeleton, at $w', (
        tester,
      ) async {
        final repo = _NoProfile();
        addTearDown(repo.dispose);
        final subs = SubscriptionsCubit(
          getProfile: GetProfileUseCase(repo),
          getMembership: GetMembershipUseCase(repo),
          getClaudeAccounts: GetClaudeAccountsUseCase(repo),
          clock: testClock,
        );
        addTearDown(subs.close);
        await subs.load();
        expect(subs.state.isError, isTrue);
        await pumpJunta(tester, w, subs, load: false);
        expect(find.byType(MtSkeleton), findsNothing);
        expect(find.text('Reintentar'), findsOneWidget);
      });
    }
  });
}
