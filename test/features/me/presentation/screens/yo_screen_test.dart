import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/me/presentation/widgets/help_sheet.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';
import '../../../../helpers/web_visitor.dart';

void main() {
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
          BlocProvider(
            create: (_) => notificationPrefsCubitOn(MemoryStorage()),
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

  testWidgets('Yo shows a real QR that encodes the verification URL', (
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
        BlocProvider(create: (_) => notificationPrefsCubitOn()),
      ],
    );
    expect(find.byType(QrImageView), findsOneWidget);
    final mark = tester.widget<MtQrMark>(find.byType(MtQrMark));
    expect(mark.data, 'https://multitecua.com/socio/verificar?n=1042');
    await tester.scrollTo(find.textContaining('Aprobada el'));
    expect(find.textContaining('Aprobada el'), findsOneWidget);
  });

  group('Yo', () {
    Future<(TestKit, FakeSettingsRepository, MemoryStorage)> pumpYo(
      WidgetTester tester,
      DemoScenario s, {
      YoNavigation? nav,
      MemoryStorage? store,
    }) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final settings = FakeSettingsRepository();
      final storage = store ?? MemoryStorage();
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await notifications.load();
      final theme = ThemeCubit(settings);
      final locale = LocaleCubit(settings);
      addTearDown(theme.close);
      addTearDown(locale.close);
      await tester.pumpMt(
        Scaffold(
          body: YoScreen(nav: nav ?? YoNavigation.none(), clock: testClock),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: notifications),
          BlocProvider.value(value: theme),
          BlocProvider.value(value: locale),
          BlocProvider(create: (_) => notificationPrefsCubitOn(storage)),
        ],
      );
      return (kit, settings, storage);
    }

    testWidgets('member card, my things and leave', (tester) async {
      await pumpYo(tester, DemoScenario.active);
      expect(find.text('Lucía Martín'), findsOneWidget);
      expect(find.textContaining('1042'), findsOneWidget);
      expect(find.text('Cambiar foto'), findsOneWidget);
      await tester.scrollTo(find.text('Mis pagos'));
      expect(find.text('Mis pagos'), findsOneWidget);
      await tester.scrollTo(find.text('Salir de Multitec'));
      expect(find.text('Salir de Multitec'), findsOneWidget);
    });

    testWidgets('theme and language switches reach their cubits', (
      tester,
    ) async {
      final (_, settings, _) = await pumpYo(tester, DemoScenario.active);
      await tester.scrollTo(find.text('Oscuro'));
      await tester.tap(find.text('Oscuro'));
      await tester.pump();
      expect(settings.mode, ThemeMode.dark);
      await tester.scrollTo(find.text('English'));
      await tester.tap(find.text('English'));
      await tester.pump();
      expect(settings.locale, const Locale('en'));
    });

    testWidgets('notification toggles are saved', (tester) async {
      final (_, _, storage) = await pumpYo(tester, DemoScenario.active);
      await tester.scrollTo(find.text('Avisos de Claude'));
      await tester.tap(find.byType(MtSwitch).last);
      await tester.pumpAndSettle();
      expect(storage.data[LocalStorageKeys.notifyClaude], '1');
    });

    testWidgets('a toggle that cannot be saved goes back and says so', (
      tester,
    ) async {
      final (_, _, storage) = await pumpYo(
        tester,
        DemoScenario.active,
        store: _FailingStorage(),
      );
      await tester.scrollTo(find.text('Avisos de Claude'));
      await tester.tap(find.byType(MtSwitch).last);
      await tester.pumpAndSettle();
      expect(storage.data[LocalStorageKeys.notifyClaude], isNull);
      expect(
        tester.widget<MtSwitch>(find.byType(MtSwitch).last).value,
        isFalse,
      );
      expect(
        find.text('No se pudo guardar el aviso. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets('leave and sign out call their routes', (tester) async {
      var left = 0;
      var out = 0;
      var app = 0;
      await pumpYo(
        tester,
        DemoScenario.active,
        nav: YoNavigation(
          fee: () {},
          application: () => app++,
          notifications: () {},
          help: () {},
          leave: () => left++,
          signOut: () => out++,
        ),
      );
      await tester.scrollTo(find.text('Salir de Multitec'));
      await tester.tap(find.text('Salir de Multitec'));
      await tester.scrollTo(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      expect(left, 1);
      expect(out, 1);
      expect(app, 0);
    });

    testWidgets('a visitor has no member card number or leave button', (
      tester,
    ) async {
      await pumpYo(tester, DemoScenario.notMember);
      expect(find.text('VISITANTE'), findsOneWidget);
      expect(find.text('Salir de Multitec'), findsNothing);
    });
  });

  // R3-design 3 and R3-functional 5: the visitor's card has no blank line;
  // "Ayuda y sugerencias" offers the mail to the board first.
  group('Yo', () {
    Future<void> pumpYo(WidgetTester tester, SubscriptionsCubit subs) async {
      final settings = FakeSettingsRepository();
      final notifications = demoNotificationsCubit();
      addTearDown(notifications.close);
      await notifications.load();
      final theme = ThemeCubit(settings);
      final locale = LocaleCubit(settings);
      addTearDown(theme.close);
      addTearDown(locale.close);
      await tester.pumpMt(
        Scaffold(
          body: Builder(
            builder: (context) => YoScreen(
              nav: YoNavigation(
                fee: () {},
                application: () {},
                notifications: () {},
                help: () => showHelpSheet(context),
                leave: () {},
                signOut: () {},
              ),
              clock: testClock,
            ),
          ),
        ),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: notifications),
          BlocProvider.value(value: theme),
          BlocProvider.value(value: locale),
          BlocProvider(
            create: (_) => notificationPrefsCubitOn(MemoryStorage()),
          ),
        ],
      );
    }

    testWidgets('a visitor without a name: "Aún no eres socio"', (
      tester,
    ) async {
      await pumpYo(tester, await visitorCubit());
      expect(find.text('VISITANTE'), findsOneWidget);
      expect(find.text('Aún no eres socio'), findsOneWidget);
      expect(find.text(''), findsNothing);
    });

    testWidgets('help: mail to the board first, then the guides', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await pumpYo(tester, kit.subscriptions);
      await tester.scrollTo(find.text('Ayuda y sugerencias'));
      await tester.tap(find.text('Ayuda y sugerencias'));
      await tester.pumpAndSettle();
      final mail = find.text('Escribir a la junta');
      final guides = find.text('Ver las guías para socios');
      expect(mail, findsOneWidget);
      expect(guides, findsOneWidget);
      expect(find.text('direccion@multitecua.com'), findsOneWidget);
      expect(
        tester.getTopLeft(mail).dy,
        lessThan(tester.getTopLeft(guides).dy),
      );
      expect(helpGuidesUrl.toString(), 'https://info.multitecua.com/');
    });
  });
}

/// Device storage that cannot write.
class _FailingStorage extends MemoryStorage {
  @override
  Future<void> saveData(String key, String value) async =>
      throw Exception('disk full');
}
