import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_service_band.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

class _NeverLinks implements LinksRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

/// A list that never arrives: the screen stays on its first load.
class _NeverServices implements ServicesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

void main() {
  group('Servicios v2', () {
    Future<void> pumpServices(WidgetTester tester, DemoScenario s) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = ServicesCubit(
        services: DemoServicesRepo(testClock),
        links: DemoLinksRepo(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        Scaffold(
          body: ServicesScreen(
            claudeNav: ClaudeNav.none(),
            onMinecraft: () {},
            clock: testClock,
          ),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: cubit),
        ],
      );
    }

    testWidgets('grouped, in Spanish, no Cloud, no board for a member', (
      tester,
    ) async {
      await pumpServices(tester, DemoScenario.active);
      expect(find.text('TUS SUSCRIPCIONES'), findsOneWidget);
      expect(find.text('SERVICIOS MULTITEC'), findsOneWidget);
      await tester.scrollTo(find.text('El chat de la asociación'));
      expect(find.text('El chat de la asociación'), findsOneWidget);
      expect(find.text("The association's chat"), findsNothing);
      expect(find.text('Cloud'), findsNothing);
      expect(find.text('JUNTA'), findsNothing);
      expect(find.text('Claude: vista de junta'), findsNothing);
    });

    testWidgets('the board sees its group last', (tester) async {
      await pumpServices(tester, DemoScenario.junta);
      await tester.scrollTo(find.text('Claude: vista de junta'));
      expect(find.text('JUNTA'), findsOneWidget);
    });

    testWidgets('a chip filters the long sections', (tester) async {
      await pumpServices(tester, DemoScenario.active);
      await tester.tap(find.text('Google'));
      await tester.pump();
      expect(find.text('Minecraft'), findsNothing);
      expect(find.text('Correo'), findsOneWidget);
    });
  });

  group('Servicios per breakpoint', () {
    Future<void> pumpServices(WidgetTester tester, double w) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = ServicesCubit(
        services: DemoServicesRepo(testClock),
        links: DemoLinksRepo(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, w, 1400);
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

  // R4-desktop 7: the subscriptions row shares one height.
  testWidgets('Servicios: band and fee card share the row height', (
    tester,
  ) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    final cubit = ServicesCubit(
      services: DemoServicesRepo(testClock),
      links: DemoLinksRepo(),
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

  group('Servicios', () {
    late MemoryStorage storage;
    late ServicesCubit cubit;
    ServicesCubit build() => ServicesCubit(
      services: DemoServicesRepo(testClock),
      links: DemoLinksRepo(),
      clock: testClock,
      storage: storage,
    );
    setUp(() async {
      storage = MemoryStorage();
      cubit = build();
      await cubit.load();
    });
    tearDown(() => cubit.close());

    Future<void> pumpServices(
      WidgetTester tester,
      DemoScenario s, {
      bool showCloud = false,
    }) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        Scaffold(
          body: ServicesScreen(
            clock: testClock,
            claudeNav: ClaudeNav.none(),
            onMinecraft: () {},
            showCloud: showCloud,
          ),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: cubit),
        ],
      );
    }

    testWidgets('native cards and the directory', (tester) async {
      await pumpServices(tester, DemoScenario.active);
      expect(find.text('Claude'), findsOneWidget);
      expect(find.text('Minecraft'), findsOneWidget);
      expect(find.text('Biblioteca'), findsOneWidget);
      expect(find.text('2 ACTIVAS'), findsOneWidget);
      expect(find.textContaining('240 libros'), findsOneWidget);
    });

    testWidgets('Cloud is not announced unless the build switches it on', (
      tester,
    ) async {
      expect(Environment.cloudEnabled, isFalse);
      await pumpServices(tester, DemoScenario.active);
      expect(find.text('Cloud'), findsNothing);
      expect(find.textContaining('desplegad'), findsNothing);
      expect(find.byIcon(Icons.cloud), findsNothing);
    });

    test('with Cloud off the cubit does not ask for the apps', () async {
      final off = ServicesCubit(
        services: DemoServicesRepo(testClock),
        links: DemoLinksRepo(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(off.close);
      await off.load();
      expect(off.state.apps, isEmpty);
    });

    testWidgets('with Cloud on, its card is there', (tester) async {
      await cubit.close();
      cubit = ServicesCubit(
        services: DemoServicesRepo(testClock),
        links: DemoLinksRepo(),
        clock: testClock,
        storage: storage,
        cloud: true,
      );
      await cubit.load();
      await pumpServices(tester, DemoScenario.active, showCloud: true);
      expect(find.text('Cloud'), findsOneWidget);
      expect(find.text('2 apps desplegadas'), findsOneWidget);
    });

    testWidgets('search filters the directory, ignoring accents and case', (
      tester,
    ) async {
      await pumpServices(tester, DemoScenario.active);
      await tester.enterText(find.byType(TextField), 'DIRECTORIO');
      await tester.pump();
      expect(find.text('Directorio de socios'), findsOneWidget);
      expect(find.text('Minecraft'), findsNothing);
      // While searching, the subscriptions step aside.
      expect(find.text('Claude'), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump();
      expect(find.text('Ningún servicio coincide'), findsOneWidget);
    });

    testWidgets('the board links are hidden from a member', (tester) async {
      await pumpServices(tester, DemoScenario.active);
      await tester.enterText(find.byType(TextField), 'actas');
      await tester.pump();
      expect(find.text('Actas de la junta'), findsNothing);
    });

    test('favourites are saved on the device and come back', () async {
      await cubit.toggleFavourite('books');
      expect(storage.data[LocalStorageKeys.favouriteLinks], contains('books'));
      final again = build();
      addTearDown(again.close);
      await again.load();
      expect(again.state.favourites.map((l) => l.id), containsAll(['books']));
      await again.toggleFavourite('books');
      expect(
        storage.data[LocalStorageKeys.favouriteLinks],
        isNot(contains('books')),
      );
    });
  });

  group('Servicios search', () {
    Future<ServicesCubit> pump(WidgetTester tester, {bool load = true}) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = ServicesCubit(
        services: load ? DemoServicesRepo(testClock) : _NeverServices(),
        links: load ? DemoLinksRepo() : _NeverLinks(),
        clock: testClock,
        storage: MemoryStorage(),
      );
      addTearDown(cubit.close);
      if (load) await cubit.load();
      await tester.pumpMt(
        Scaffold(
          body: ServicesScreen(
            claudeNav: ClaudeNav.none(),
            onMinecraft: () {},
            clock: testClock,
          ),
        ),
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: cubit),
        ],
      );
      return cubit;
    }

    testWidgets('no count before the list is in', (tester) async {
      await pump(tester, load: false);
      expect(find.text('Buscar servicios'), findsOneWidget);
      expect(find.textContaining('Buscar en'), findsNothing);
    });

    testWidgets('the count once loaded, with the right plural', (tester) async {
      await pump(tester);
      expect(find.textContaining(RegExp(r'Buscar en \d+ servicios')), findsOne);
      expect(find.text('Buscar servicios'), findsNothing);
    });
  });
}
