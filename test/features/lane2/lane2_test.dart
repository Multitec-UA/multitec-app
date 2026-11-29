import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/junta/data/repositories/demo_junta_repository.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/links/data/repositories/demo_links_repository.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multitec_app/features/services/data/repositories/demo_services_repository.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';

import '../../helpers/pump_mt.dart';

void main() {
  group('Agenda', () {
    late AgendaCubit cubit;
    setUp(() async {
      cubit = AgendaCubit(DemoEventsRepository(testClock), testClock);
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

  group('Servicios', () {
    late MemoryStorage storage;
    late ServicesCubit cubit;
    ServicesCubit build() => ServicesCubit(
      services: DemoServicesRepository(testClock),
      links: DemoLinksRepository(),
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
        services: DemoServicesRepository(testClock),
        links: DemoLinksRepository(),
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
        services: DemoServicesRepository(testClock),
        links: DemoLinksRepository(),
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

  group('Minecraft', () {
    late MinecraftCubit cubit;
    setUp(() async {
      cubit = MinecraftCubit(DemoServicesRepository(testClock), testClock);
      await cubit.load();
    });
    tearDown(() => cubit.close());

    Future<void> pumpMc(WidgetTester tester) => tester.pumpMt(
      const MinecraftScreen(clock: testClock),
      providers: [BlocProvider.value(value: cubit)],
    );

    testWidgets('shows addresses, access and 2 de 10', (tester) async {
      await pumpMc(tester);
      expect(find.text('mc.multitecua.com:25565'), findsOneWidget);
      expect(find.text('mc.multitecua.com:19132'), findsOneWidget);
      await tester.scrollTo(find.text('2 de 10'));
      expect(find.text('2 de 10'), findsOneWidget);
      expect(find.text('Casa'), findsOneWidget);
      expect(
        find.textContaining('Tu IP actual no está en la lista'),
        findsOneWidget,
      );
    });

    testWidgets('allow my IP adds an address and turns the button off', (
      tester,
    ) async {
      await pumpMc(tester);
      await tester.tap(find.text('Permitir mi IP actual'));
      await tester.pumpAndSettle();
      await tester.scrollTo(find.text('3 de 10'));
      expect(find.text('3 de 10'), findsOneWidget);
      expect(
        find.textContaining('Tu IP actual no está en la lista'),
        findsNothing,
      );
      final b = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Permitir mi IP actual'),
      );
      expect(b.onPressed, isNull);
    });

    testWidgets('remove takes an address off', (tester) async {
      await pumpMc(tester);
      await tester.scrollTo(find.text('Casa'));
      await tester.tap(find.byTooltip('Quitar dirección').first);
      await tester.pumpAndSettle();
      expect(cubit.state.server!.myAllowedIps.length, 1);
      expect(find.text('Casa'), findsNothing);
    });

    testWidgets('copy puts the address in the clipboard', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpMc(tester);
      await tester.tap(find.byTooltip('Copiar dirección').first);
      await tester.pump();
      expect(copied, 'mc.multitecua.com:25565');
    });
  });

  group('Yo', () {
    Future<(TestKit, FakeSettingsRepository, MemoryStorage)> pumpYo(
      WidgetTester tester,
      DemoScenario s, {
      YoNavigation? nav,
    }) async {
      final kit = TestKit(s);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final settings = FakeSettingsRepository();
      final storage = MemoryStorage();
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
          BlocProvider(create: (_) => NotificationPrefsCubit(storage)),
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

  group('Junta', () {
    // R2-functional 10: a visitor who types /board fires no /junta/* call.
    testWidgets('a visitor never loads the board data', (tester) async {
      final cubit = JuntaCubit(
        DemoJuntaRepository(),
        DemoLinksRepository(),
        testClock,
      );
      addTearDown(cubit.close);
      final kit = TestKit(DemoScenario.notMember);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        const Scaffold(body: JuntaScreen(clock: testClock)),
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: kit.subscriptions),
        ],
      );
      expect(cubit.state.status.isInitial, isTrue);
    });

    testWidgets('summary, approvals, services and links', (tester) async {
      final cubit = JuntaCubit(
        DemoJuntaRepository(),
        DemoLinksRepository(),
        testClock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        const Scaffold(body: JuntaScreen(clock: testClock)),
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: kit.subscriptions),
        ],
      );
      expect(find.text('268'), findsOneWidget);
      expect(find.text('127'), findsOneWidget);
      expect(find.text('de 150 plazas Claude en uso'), findsOneWidget);
      expect(find.text('Marcos'), findsOneWidget);
      expect(find.text('Revisar'), findsNWidgets(3));
      await tester.scrollTo(find.text('Claude: vista de junta'));
      expect(find.text('Claude: vista de junta'), findsOneWidget);
    });

    testWidgets('approving removes the application', (tester) async {
      final cubit = JuntaCubit(
        DemoJuntaRepository(),
        DemoLinksRepository(),
        testClock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        const Scaffold(body: JuntaScreen(clock: testClock)),
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: kit.subscriptions),
        ],
      );
      await tester.tap(find.text('Revisar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aprobar alta'));
      await tester.pumpAndSettle();
      expect(find.text('Marcos'), findsNothing);
      expect(find.text('Revisar'), findsNWidgets(2));
    });
  });

  group('Avisos', () {
    testWidgets('one title, filters and mark as read', (tester) async {
      final cubit = demoNotificationsCubit();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const NotificationsScreen(clock: testClock),
        providers: [BlocProvider.value(value: cubit)],
      );
      // The title is only the app bar one.
      expect(find.text('AVISOS'), findsOneWidget);
      expect(cubit.state.unread, 2);
      await tester.tap(find.text('Eventos'));
      await tester.pump();
      expect(find.textContaining('Taller de Flutter'), findsOneWidget);
      expect(find.textContaining('Cobro de Claude'), findsNothing);
      await tester.tap(find.text('Marcar leídos'));
      await tester.pumpAndSettle();
      expect(cubit.state.unread, 0);
    });
  });
}
