// F10: round 5 app fixes (audits R5-functional, R5-design, R5-desktop).
// Each test names the finding it pins. Where a fix could reach the phone,
// 390 is checked too.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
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
import 'package:multitec_app/features/junta/data/repositories/demo_junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_choose_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/fee_manage_screen.dart';

import '../../helpers/pump_mt.dart';

void size(WidgetTester tester, double w, double h) {
  tester.view
    ..physicalSize = Size(w, h)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app(Widget home, {ThemeData? theme}) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: theme ?? themeLight,
  home: home,
);

/// A member whose "add account" is blocked for [why] (or open when null).
class _Seats extends DemoSubscriptionsRepository {
  _Seats(this.why) : super(DemoScenarioStore(), testClock);

  final ClaudeAddBlocked? why;

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    final base = (await super.getClaudeAccounts()).tryGetSuccess()!;
    return Success(
      ClaudeAccounts(
        accounts: base.accounts,
        monthTotalCents: base.monthTotalCents,
        tiers: base.tiers,
        addBlocked: why,
        canAdd: why == null,
        nextWorkspace: why == null ? base.accounts.first.workspace : null,
        capacityFree: 100,
        capacityTotal: 150,
      ),
    );
  }
}

Future<SubscriptionsCubit> seatsCubit(ClaudeAddBlocked? why) async {
  final repo = _Seats(why);
  addTearDown(repo.dispose);
  final cubit = SubscriptionsCubit(
    getProfile: GetProfileUseCase(repo),
    getMembership: GetMembershipUseCase(repo),
    getClaudeAccounts: GetClaudeAccountsUseCase(repo),
    clock: testClock,
  );
  addTearDown(cubit.close);
  await cubit.load();
  return cubit;
}

/// The Claude account actions on the same seats repository.
ClaudeAccountsCubit seatsActions(ClaudeAddBlocked? why) {
  final repo = _Seats(why);
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
}

void main() {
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
      cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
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

  // R5-design 1: a blocked add kept the "Tipo de la cuenta nueva" heading
  // over nothing to choose.
  group('Blocked add: no "Tipo de la cuenta nueva" heading', () {
    for (final w in [390.0, 1280.0]) {
      for (final why in [
        ClaudeAddBlocked.allWorkspacesTaken,
        ClaudeAddBlocked.noWorkspace,
        ClaudeAddBlocked.programmeFull,
      ]) {
        testWidgets('${why.name} at $w', (tester) async {
          final subs = await seatsCubit(why);
          size(tester, w, 1200);
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: subs),
                BlocProvider.value(value: seatsActions(why)),
              ],
              child: app(const ClaudeChooseScreen()),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.textContaining('No se puede'), findsOneWidget);
          expect(find.text('Tipo de la cuenta nueva'), findsNothing);
          expect(find.text('TIPO DE LA CUENTA NUEVA'), findsNothing);
        });
      }
      testWidgets('open add keeps the heading at $w', (tester) async {
        final subs = await seatsCubit(null);
        size(tester, w, 1200);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: subs),
              BlocProvider.value(value: seatsActions(null)),
            ],
            child: app(const ClaudeChooseScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Tipo de la cuenta nueva').evaluate().length +
              find.text('TIPO DE LA CUENTA NUEVA').evaluate().length,
          1,
        );
      });
    }
  });

  // R5-desktop 1: in dark the sunken grey was the card colour.
  group('dark: sunken fills differ from the card', () {
    testWidgets('Junta bar track', (tester) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = JuntaCubit(
        DemoJuntaRepository(),
        DemoLinksRepository(),
        testClock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, 1440, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: kit.subscriptions),
          ],
          child: app(
            const Scaffold(body: JuntaScreen(clock: testClock)),
            theme: themeDark,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byWidgetPredicate((w) => w is ColoredBox);
      final parts = bar
          .evaluate()
          .where((e) => tester.getSize(find.byWidget(e.widget)).height == 8)
          .map((e) => (e.widget as ColoredBox).color)
          .toList();
      expect(parts, contains(MtColors.dark.accent));
      final track = parts.where((c) => c != MtColors.dark.accent).toList();
      expect(track, isNotEmpty);
      for (final c in track) {
        expect(c, isNot(MtColors.dark.inkRaised));
      }
    });

    testWidgets('line button hover', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Center(
              child: MtBtn(
                label: 'Ver',
                kind: MtBtnKind.line,
                onPressed: () {},
              ),
            ),
          ),
          theme: themeDark,
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Ver')));
      await tester.pumpAndSettle();
      final m = tester.widget<Material>(
        find.descendant(
          of: find.byType(MtBtn),
          matching: find.byType(Material),
        ),
      );
      expect(m.color, isNot(MtColors.dark.inkRaised));
      expect(m.color, isNot(Colors.transparent));
    });

    test('light keeps its value', () {
      expect(MtColors.light.sunkenFill, MtColors.light.inkSunken);
      expect(MtColors.dark.inkSunken, MtPalette.gris5);
    });
  });

  // R5-desktop 2: the back arrow sat 14 px in from the title edge.
  testWidgets('breadcrumb arrow on the title edge, hit box still 44', (
    tester,
  ) async {
    for (final w in [1024.0, 1280.0, 1440.0]) {
      size(tester, w, 800);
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
      // The Icon fills its 44 box and paints the 16 px glyph in the middle.
      final glyph = tester.getCenter(find.byIcon(Icons.arrow_back)).dx - 8;
      final title = tester.getRect(find.text('MI CUOTA'));
      expect(glyph, closeTo(title.left, 1), reason: '$w');
      final box = tester.getRect(
        find.ancestor(
          of: find.byIcon(Icons.arrow_back),
          matching: find.byType(InkWell),
        ),
      );
      expect(box.size, const Size(44, 44));
    }
  });

  // R5-desktop 3: a top rule under the photo on the event page.
  testWidgets('event page: no rule under the photo; the pane keeps both', (
    tester,
  ) async {
    final cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
    addTearDown(cubit.close);
    await cubit.load();
    final e = cubit.state.visible.first;
    Border factsBorder() {
      final box = tester.widget<Container>(
        find
            .ancestor(
              of: find.byType(Wrap),
              matching: find.descendant(
                of: find.byType(EventDetailPanel),
                matching: find.byType(Container),
              ),
            )
            .first,
      );
      return (box.decoration! as BoxDecoration).border! as Border;
    }

    size(tester, 1280, 1200);
    await tester.pumpWidget(
      BlocProvider<AgendaCubit>.value(
        value: cubit,
        child: app(EventDetailScreen(eventId: e.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(factsBorder().top, BorderSide.none);
    expect(factsBorder().bottom, isNot(BorderSide.none));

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
    expect(factsBorder().top, isNot(BorderSide.none));
    expect(factsBorder().bottom, isNot(BorderSide.none));
  });

  // R5-desktop 4: selecting a row moved its text 2 px.
  testWidgets('Agenda: the selected row does not move its text', (
    tester,
  ) async {
    final cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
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

  // R5-desktop 5: danger cards padded 24, and Mi cuota's had no title.
  group('danger cards: 16 like the others, with a title', () {
    Future<double> textInset(WidgetTester tester, String title) async {
      final t = tester.getRect(find.text(title));
      final card = tester.getRect(
        find.ancestor(of: find.text(title), matching: find.byType(MtBox)).first,
      );
      return t.left - card.left;
    }

    testWidgets('Mi cuota', (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      size(tester, 1280, 1600);
      await tester.pumpWidget(
        BlocProvider<SubscriptionsCubit>.value(
          value: kit.subscriptions,
          child: app(
            FeeManageScreen(
              onCancel: () {},
              onRenew: () {},
              onJoin: () {},
              clock: testClock,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Cancelar la renovación'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(await textInset(tester, 'Cancelar la renovación'), 17);
    });

    testWidgets('Yo', (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final settings = FakeSettingsRepository();
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      final theme = ThemeCubit(settings);
      final locale = LocaleCubit(settings);
      addTearDown(theme.close);
      addTearDown(locale.close);
      size(tester, 1280, 1600);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider.value(value: notifications),
            BlocProvider.value(value: theme),
            BlocProvider.value(value: locale),
            BlocProvider(
              create: (_) => NotificationPrefsCubit(MemoryStorage()),
            ),
          ],
          child: app(
            Scaffold(
              body: YoScreen(nav: YoNavigation.none(), clock: testClock),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Dejar la asociación'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(await textInset(tester, 'Dejar la asociación'), 17);
    });
  });

  // R5-desktop 6: Tab never reached the rail member, which opens a dialog.
  testWidgets('rail member: Tab reaches it, Enter opens the photo dialog', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final notifications = demoNotificationsCubit();
    addTearDown(notifications.close);
    await notifications.load();
    size(tester, 1440, 900);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: notifications),
        ],
        child: app(
          Scaffold(
            body: Row(
              children: [
                ShellRail(current: 0, onTab: (_) {}, onNotices: () {}),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final member = tester.widget<InkWell>(
      find
          .ancestor(of: find.byType(MtAvatar), matching: find.byType(InkWell))
          .first,
    );
    var reached = false;
    for (var i = 0; i < 12 && !reached; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final f = FocusManager.instance.primaryFocus?.context;
      reached = f?.findAncestorWidgetOfExactType<InkWell>() == member;
    }
    expect(reached, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });
}
