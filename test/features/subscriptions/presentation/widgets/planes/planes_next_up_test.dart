import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../../helpers/pump_mt.dart';

class _MockEventsRepository extends Mock implements EventsRepository {}

class _MockGetAnnouncementsUseCase extends Mock
    implements GetAnnouncementsUseCase {}

void main() {
  Future<void> pumpHome(
    WidgetTester tester,
    Locale locale, {
    double width = 390,
    AgendaCubit? agenda,
    AnnouncementsCubit? notices,
  }) async {
    final kit = TestKit(DemoScenario.active);
    addTearDown(kit.dispose);
    await kit.subscriptions.load();
    tester.view
      ..physicalSize = Size(width * 3, 844 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SubscriptionsCubit>.value(value: kit.subscriptions),
          BlocProvider<AgendaCubit>(create: (_) => agenda ?? demoAgendaCubit()),
          BlocProvider<AnnouncementsCubit>(
            create: (_) => notices ?? demoAnnouncementsCubit(),
          ),
        ],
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

  group('next event and latest notice come from the cubits', () {
    late EventsRepository events;
    late GetAnnouncementsUseCase getAnnouncements;

    setUp(() {
      events = _MockEventsRepository();
      getAnnouncements = _MockGetAnnouncementsUseCase();
    });

    Future<void> pumpWith(WidgetTester tester) => pumpHome(
      tester,
      const Locale('es'),
      agenda: AgendaCubit(events, testClock),
      notices: AnnouncementsCubit(getAnnouncements),
    );

    testWidgets('the soonest confirmed event and the newest member notice', (
      tester,
    ) async {
      when(() => events.getEvents()).thenAnswer(
        (_) async => Success([
          MtEvent(
            id: 'past',
            title: 'Ya pasado',
            startsAt: DateTime(2026, 11, 1, 18),
            category: EventCategory.talk,
          ),
          MtEvent(
            id: 'tentative',
            title: 'Por confirmar',
            startsAt: DateTime(2026, 11, 29, 18),
            category: EventCategory.talk,
            tentative: true,
          ),
          MtEvent(
            id: 'next',
            title: 'Charla de cohetes',
            startsAt: DateTime(2026, 12, 2, 18),
            category: EventCategory.rockets,
          ),
        ]),
      );
      when(() => getAnnouncements()).thenAnswer(
        (_) async => Success([
          Announcement(
            id: 'b',
            title: 'Solo junta',
            summary: '',
            publishedAt: DateTime(2026, 11, 27),
            boardOnly: true,
          ),
          Announcement(
            id: 'm',
            title: 'Asamblea general',
            summary: '',
            publishedAt: DateTime(2026, 11, 25),
          ),
        ]),
      );

      await pumpWith(tester);
      await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);

      expect(find.text('PRÓXIMO EVENTO'), findsOneWidget);
      expect(find.text('Charla de cohetes'), findsOneWidget);
      expect(find.text('Por confirmar'), findsNothing);
      expect(find.text('Ya pasado'), findsNothing);
      expect(find.text('Asamblea general'), findsOneWidget);
      expect(find.text('Solo junta'), findsNothing);
    });

    testWidgets('on failure: no event section and the empty notice row', (
      tester,
    ) async {
      const failure = GenericFailure(code: 'boom');
      when(
        () => events.getEvents(),
      ).thenAnswer((_) async => const Error(failure));
      when(
        () => getAnnouncements(),
      ).thenAnswer((_) async => const Error(failure));

      await pumpWith(tester);
      await tester.scrollUntilVisible(find.text('ÚLTIMO AVISO'), 200);

      expect(find.text('PRÓXIMO EVENTO'), findsNothing);
      expect(find.text('Sin avisos nuevos'), findsOneWidget);
    });
  });
}
