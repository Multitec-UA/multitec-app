import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/repositories/demo_announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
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

  Future<void> pumpHome(
    WidgetTester tester,
    Locale locale, {
    double width = 390,
  }) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    tester.view
      ..physicalSize = Size(width * 3, 844 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<SubscriptionsCubit>.value(
        value: kit.subscriptions,
        child: MaterialApp(
          locale: locale,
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

  testWidgets('each item at the bottom of the home says what it is', (
    tester,
  ) async {
    await pumpHome(tester, const Locale('es'));
    expect(find.text('LO SIGUIENTE'), findsNothing);
    await tester.scrollUntilVisible(find.text('PRÓXIMO EVENTO'), 200);
    expect(find.text('PRÓXIMO EVENTO'), findsOneWidget);
    expect(find.text('Cena de socios'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);
    expect(find.text('ÚLTIMO AVISO'), findsOneWidget);
  });

  testWidgets('English titles', (tester) async {
    // A large phone: on the charge day the seat card's "Today" countdown
    // overflows 390 px in the test font, which is not what this test checks.
    await pumpHome(tester, const Locale('en'), width: 430);
    await tester.scrollUntilVisible(find.text('LATEST NOTICE'), 200);
    expect(find.text('NEXT EVENT'), findsOneWidget);
    expect(find.text('LATEST NOTICE'), findsOneWidget);
    expect(find.text('COMING UP'), findsNothing);
  });
}
