import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/fee_manage_screen.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

void main() {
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
  group('partial failures', () {
    testWidgets('receipts that cannot be read are not "no payments"', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final m = kit.subscriptions.state.membership!;
      kit.subscriptions.emit(
        kit.subscriptions.state.copyWith(
          membership: m.copyWith(invoices: const [], invoicesUnavailable: true),
        ),
      );
      await tester.pumpMt(
        FeeManageScreen(
          onCancel: () {},
          onRenew: () {},
          onJoin: () {},
          clock: testClock,
        ),
        providers: [
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
        ],
      );
      await tester.scrollTo(find.textContaining('Ahora no se pueden mostrar'));
      expect(find.textContaining('Ahora no se pueden mostrar'), findsOneWidget);
      expect(
        find.text('No hay recibos en Stripe para esta cuota.'),
        findsNothing,
      );
    });
  });
}
