import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/web_visitor.dart';

/// The member's Minecraft answer when they have no row in the access feed.
class _NoAccess extends DemoServicesRepo {
  _NoAccess() : super(testClock);

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() async =>
      const Success(
        ServiceStatus(
          online: true,
          playersOnline: 2,
          playersMax: 20,
          version: '26.3',
        ),
      );
}

Future<void> _pumpMinecraft(
  WidgetTester tester, {
  SubscriptionsCubit? subs,
  VoidCallback? onJoin,
}) async {
  final cubit = minecraftCubitOn(_NoAccess());
  addTearDown(cubit.close);
  await cubit.load();
  await tester.pumpMt(
    MinecraftScreen(clock: testClock, onJoin: onJoin),
    providers: [
      BlocProvider.value(value: cubit),
      BlocProvider.value(value: subs ?? await memberSubscriptions()),
    ],
  );
}

void main() {
  group('Minecraft', () {
    late MinecraftCubit cubit;
    setUp(() async {
      cubit = minecraftCubitOn(DemoServicesRepo(testClock));
      await cubit.load();
    });
    tearDown(() => cubit.close());

    Future<void> pumpMc(WidgetTester tester) async => tester.pumpMt(
      const MinecraftScreen(clock: testClock),
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: await memberSubscriptions()),
      ],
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

  // R2-functional 3: the feed's date at 00:00 against "now" at 10:00.
  testWidgets('Minecraft counts calendar days, as the portal does', (
    tester,
  ) async {
    final cubit = minecraftCubitOn(DemoServicesRepo(testClock));
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpMt(
      const MinecraftScreen(clock: testClock),
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: await memberSubscriptions()),
      ],
    );
    // The demo access ends 312 calendar days after today (a date, 00:00).
    await tester.scrollTo(find.textContaining('Tu acceso vale'));
    expect(find.text('Tu acceso vale 312 días más'), findsOneWidget);
  });

  // R3-design 1: no access row is not "caduca hoy".
  group('Minecraft without access', () {
    testWidgets('a member: one sentence, no ring, no day count', (
      tester,
    ) async {
      await _pumpMinecraft(tester);
      await tester.scrollTo(
        find.text('Todavía no has autorizado ninguna conexión.'),
      );
      expect(find.text('Tu acceso caduca hoy'), findsNothing);
      expect(find.textContaining('Tu acceso vale'), findsNothing);
      expect(find.text('días'), findsNothing);
      expect(
        find.text('Todavía no has autorizado ninguna conexión.'),
        findsOneWidget,
      );
      expect(find.text('SIN ACCESO'), findsOneWidget);
      // The way to do it stays (the app's own allowlist here, no server
      // features registered; the web build sends to minecraft.multitecua.com).
      expect(
        find.text('Permite tu IP actual para jugar desde aquí.'),
        findsOneWidget,
      );
      expect(find.text('Permitir mi IP actual'), findsOneWidget);
    });

    testWidgets('a visitor: Minecraft is for members, with the way in', (
      tester,
    ) async {
      final subs = await visitorCubit();
      var joined = 0;
      await _pumpMinecraft(tester, subs: subs, onJoin: () => joined++);
      await tester.scrollTo(find.text('Minecraft es para socios.'));
      expect(find.text('Minecraft es para socios.'), findsOneWidget);
      expect(find.text('Tu acceso caduca hoy'), findsNothing);
      expect(find.text('Gestionar mis conexiones'), findsNothing);
      expect(find.text('Direcciones autorizadas'), findsNothing);
      await tester.scrollTo(find.text('Únete a Multitec'));
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });
  });

  // A deep link to /minecraft before anything loaded the profile: no member
  // text first, then the visitor's.
  testWidgets(
    'Minecraft opened first: the visitor text once the profile is in',
    (tester) async {
      final subs = await visitorCubit(load: false);
      await _pumpMinecraft(tester, subs: subs, onJoin: () {});
      expect(
        find.text('Todavía no has autorizado ninguna conexión.'),
        findsNothing,
      );
      await tester.pumpAndSettle();
      await tester.scrollTo(find.text('Minecraft es para socios.'));
      expect(find.text('Minecraft es para socios.'), findsOneWidget);
    },
  );
}
