// F11: round 6 app fixes (audits R6-design, R6-desktop).
// Each test names the finding it pins. Each one failed on the code before
// the fix (negative control, run by hand on 4f0c175's lib/).
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/junta/data/repositories/demo_junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';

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

const _tabs = ['planes', 'agenda', 'services', 'me', 'board'];

void main() {
  // R6-design 1: on every tab page the branch navigator's ModalBarrier
  // (BlockSemantics) hid the rail and the top bar from screen readers.
  group('shell: rail and top bar stay in the semantics tree', () {
    Future<void> pumpShell(WidgetTester tester, String tab) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await notifications.load();
      final router = GoRouter(
        initialLocation: '/$tab',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) =>
                ScaffoldWithNestedNavigation(navigationShell: shell),
            branches: [
              for (final p in _tabs)
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/$p',
                      builder: (_, _) =>
                          Scaffold(body: Center(child: Text('page-$p'))),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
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
      await tester.pumpAndSettle();
      expect(find.text('page-$tab'), findsOneWidget);
    }

    for (final tab in _tabs) {
      testWidgets('1280: the rail on /$tab', (tester) async {
        final handle = tester.ensureSemantics();
        size(tester, 1280, 800);
        await pumpShell(tester, tab);
        for (final label in [
          'Planes',
          'Agenda',
          'Servicios',
          'Yo',
          'Junta',
          'Avisos',
        ]) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        expect(find.bySemanticsLabel(RegExp('^Tu perfil: ')), findsOneWidget);
        expect(find.bySemanticsLabel('page-$tab'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('390: the bell and the avatar on /$tab', (tester) async {
        final handle = tester.ensureSemantics();
        size(tester, 390, 844);
        await pumpShell(tester, tab);
        // The bell is the only "Avisos" on the phone (not a bottom tab).
        expect(find.bySemanticsLabel('Avisos'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('^Tu perfil: ')), findsOneWidget);
        // The bottom bar was never hidden; it still is there.
        expect(find.bySemanticsLabel('Agenda'), findsOneWidget);
        expect(find.bySemanticsLabel('page-$tab'), findsOneWidget);
        handle.dispose();
      });
    }
  });

  // R6-design 2 / R6-desktop 1: the rail member's hover was Gris 1 in
  // light, the rail's own background, and its avatar hugged the fill.
  group('rail member: hover and inset like the rail items', () {
    Future<void> pumpRail(WidgetTester tester, ThemeData theme) async {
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
            theme: theme,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder memberInk() => find
        .ancestor(of: find.byType(MtAvatar), matching: find.byType(InkWell))
        .first;

    Color? fillUnder(WidgetTester tester, Finder ink) {
      final box = tester.widget<Container>(
        find.descendant(of: ink, matching: find.byType(Container)).first,
      );
      return (box.decoration as BoxDecoration?)?.color;
    }

    for (final (name, theme, colors) in [
      ('light', themeLight, MtColors.light),
      ('dark', themeDark, MtColors.dark),
    ]) {
      testWidgets('$name: the member hover is the rail item hover', (
        tester,
      ) async {
        await pumpRail(tester, theme);
        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        // A rail item that is not the current one.
        final item = find
            .ancestor(of: find.text('Agenda'), matching: find.byType(InkWell))
            .first;
        await mouse.moveTo(tester.getCenter(item));
        await tester.pumpAndSettle();
        final itemFill = fillUnder(tester, item);
        await mouse.moveTo(tester.getCenter(memberInk()));
        await tester.pumpAndSettle();
        final memberFill = fillUnder(tester, memberInk());
        expect(memberFill, isNotNull);
        expect(memberFill, itemFill);
        expect(memberFill, isNot(colors.ink), reason: 'rail background');
      });
    }

    testWidgets('the avatar sits on the rail icons line', (tester) async {
      await pumpRail(tester, themeLight);
      final icon = tester.getRect(
        find
            .descendant(
              of: find
                  .ancestor(
                    of: find.text('Agenda'),
                    matching: find.byType(InkWell),
                  )
                  .first,
              matching: find.byType(Icon),
            )
            .first,
      );
      final avatar = tester.getRect(find.byType(MtAvatar));
      final fill = tester.getRect(memberInk());
      expect(avatar.left, icon.left);
      expect(avatar.left - fill.left, 12);
    });
  });

  // R6-desktop 2: on desktop Yo the danger card had no section title.
  testWidgets('Yo desktop: "Salir de Multitec" titles the danger card', (
    tester,
  ) async {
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
          BlocProvider(create: (_) => NotificationPrefsCubit(MemoryStorage())),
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
    final title = find.text('SALIR DE MULTITEC');
    expect(title, findsOneWidget);
    expect(
      find.ancestor(of: title, matching: find.byType(MtSectionTitle)),
      findsOneWidget,
    );
    final card = tester.getRect(
      find
          .ancestor(
            of: find.text('Dejar la asociación'),
            matching: find.byType(MtBox),
          )
          .first,
    );
    final t = tester.getRect(title);
    expect(t.bottom, lessThan(card.top));
    // Right above it: 12 below the title's rule, like the other sections.
    expect(card.top - t.bottom, lessThan(32));
  });

  // R6-desktop 3: the dark Junta track was Gris 4 at 40 % (1.31 : 1), not
  // Gris 4 as in mockup 05 (2.09 : 1).
  for (final (name, theme, track) in [
    ('dark', themeDark, MtPalette.gris4),
    ('light', themeLight, MtColors.light.sunkenFill),
  ]) {
    testWidgets('Junta bar track in $name', (tester) async {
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
            theme: theme,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final accent = theme.brightness == Brightness.dark
          ? MtColors.dark.accent
          : MtColors.light.accent;
      final parts = find
          .byWidgetPredicate((w) => w is ColoredBox)
          .evaluate()
          .where((e) => tester.getSize(find.byWidget(e.widget)).height == 8)
          .map((e) => (e.widget as ColoredBox).color)
          .where((c) => c != accent)
          .toList();
      expect(parts, isNotEmpty);
      for (final c in parts) {
        expect(c, track);
      }
    });
  }
}
