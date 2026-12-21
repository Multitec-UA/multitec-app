import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/router/widgets/shell_top_bar.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';

import '../../helpers/pump_mt.dart';
import '../../helpers/sized_app.dart';

const _tabs = ['planes', 'agenda', 'services', 'me', 'board'];

void main() {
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
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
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

  // S3: the shell runs no demo logic of its own; bootstrap decides and the
  // router passes the values in.
  group('demo values', () {
    Future<TestKit> pumpShell(
      WidgetTester tester, {
      void Function(BuildContext)? onAvatarLongPress,
      bool simulateOffline = false,
    }) async {
      tester.usePhoneSurface();
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => ScaffoldWithNestedNavigation(
              navigationShell: shell,
              onAvatarLongPress: onAvatarLongPress,
              simulateOffline: simulateOffline,
            ),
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
      addTearDown(router.dispose);
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: kit.subscriptions),
            BlocProvider.value(value: notifications),
            RepositoryProvider<DemoScenarioRepository>(
              create: (_) => _DemoScenarios(kit.store),
            ),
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
      return kit;
    }

    testWidgets('no long-press callback: the avatar has no demo switch', (
      tester,
    ) async {
      await pumpShell(tester);
      final bar = tester.widget<ShellTopBar>(find.byType(ShellTopBar));
      expect(bar.onAvatarLongPress, isNull);
    });

    testWidgets('a long-press callback runs on the avatar long-press', (
      tester,
    ) async {
      var pressed = 0;
      await pumpShell(tester, onAvatarLongPress: (_) => pressed++);
      final bar = tester.widget<ShellTopBar>(find.byType(ShellTopBar));
      expect(bar.onAvatarLongPress, isNotNull);
      bar.onAvatarLongPress!();
      expect(pressed, 1);
    });

    testWidgets('simulateOffline: reads fail after the first load', (
      tester,
    ) async {
      final kit = await pumpShell(tester, simulateOffline: true);
      expect(kit.store.isOffline, isTrue);
    });

    testWidgets('without simulateOffline the demo stays online', (
      tester,
    ) async {
      final kit = await pumpShell(tester);
      expect(kit.store.isOffline, isFalse);
    });
  });
}

/// The demo store seen only through its domain interface: the store itself
/// is a Listenable, which a plain provider refuses in debug.
class _DemoScenarios implements DemoScenarioRepository {
  _DemoScenarios(this._store);

  final DemoScenarioStore _store;

  @override
  DemoScenario get scenario => _store.scenario;

  @override
  Future<void> select(DemoScenario scenario) => _store.select(scenario);

  @override
  void simulateOffline() => _store.simulateOffline();
}
