// F8: round 4 app fixes (audits R4-desktop, R4-design, R4-functional).
// Each group names the finding it pins; the phone side is checked at 390 so
// a desktop fix cannot change the phone.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/repositories/demo_announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/data/repositories/demo_events_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_choose_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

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

/// An active member whose "add account" is blocked for [why].
class _Blocked extends DemoSubscriptionsRepository {
  _Blocked(this.why) : super(DemoScenarioStore(), testClock);

  final ClaudeAddBlocked why;

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    final base = (await super.getClaudeAccounts()).tryGetSuccess()!;
    return Success(
      ClaudeAccounts(
        accounts: base.accounts,
        monthTotalCents: base.monthTotalCents,
        tiers: base.tiers,
        addBlocked: why,
        capacityFree: 100,
        capacityTotal: 150,
      ),
    );
  }
}

Future<SubscriptionsCubit> blockedCubit(ClaudeAddBlocked why) async {
  final repo = _Blocked(why);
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

/// The Claude account actions on the same blocked repository.
ClaudeAccountsCubit blockedActions(ClaudeAddBlocked why) {
  final repo = _Blocked(why);
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
}

void main() {
  // R4-functional 1: the band's buttons on Planes did nothing.
  group('Planes: the Claude band buttons lead somewhere', () {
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

    for (final w in [390.0, 1440.0]) {
      testWidgets('"Gestionar" calls manage at $w', (tester) async {
        final kit = TestKit(DemoScenario.active);
        addTearDown(kit.dispose);
        await kit.subscriptions.load();
        var managed = 0;
        size(tester, w, 1600);
        await tester.pumpWidget(
          BlocProvider<SubscriptionsCubit>.value(
            value: kit.subscriptions,
            child: app(
              Scaffold(
                body: PlanesScreen(
                  nav: PlanesNavigation.none(),
                  claudeNav: ClaudeNav(
                    manage: () => managed++,
                    choose: () {},
                    add: () {},
                    portal: (_) {},
                  ),
                  clock: testClock,
                  showNextUp: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final btn = find.text('Gestionar');
        await tester.ensureVisible(btn.first);
        await tester.pumpAndSettle();
        await tester.tap(btn.first);
        expect(managed, 1);
      });
    }

    test('the router never hands a screen the do-nothing ClaudeNav', () {
      final src = File('lib/core/router/app_router.dart').readAsStringSync();
      expect(src, isNot(contains('ClaudeNav.none()')));
      // Planes and Servicios both get the real one.
      expect(
        'claudeNav: _claudeNav(context)'.allMatches(src).length,
        greaterThanOrEqualTo(2),
      );
    });
  });

  // R4-functional 2: a blocked "Añadir otra cuenta" on the phone showed both
  // plan cards, selectable, with no button.
  group('Blocked add on the phone: the note, no plan cards', () {
    for (final why in [
      ClaudeAddBlocked.allWorkspacesTaken,
      ClaudeAddBlocked.programmeFull,
      ClaudeAddBlocked.noWorkspace,
    ]) {
      testWidgets(why.name, (tester) async {
        final subs = await blockedCubit(why);
        await tester.pumpMt(
          const ClaudeChooseScreen(),
          providers: [
            BlocProvider.value(value: subs),
            BlocProvider.value(value: blockedActions(why)),
          ],
        );
        await tester.pump();
        expect(find.textContaining('No se puede añadir'), findsOneWidget);
        expect(find.byType(MtTierOption), findsNothing);
      });
    }
  });

  // R4-design 6: the no-workspace note repeated its title and gave no reason.
  testWidgets('no workspace: a reason and what to do', (tester) async {
    final subs = await blockedCubit(ClaudeAddBlocked.noWorkspace);
    await tester.pumpMt(
      const ClaudeChooseScreen(),
      providers: [
        BlocProvider.value(value: subs),
        BlocProvider.value(value: blockedActions(ClaudeAddBlocked.noWorkspace)),
      ],
    );
    await tester.pump();
    expect(
      find.textContaining(
        'Ahora no hay ningún espacio de Claude con sitio. '
        'Vuelve a mirar más adelante.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Ahora mismo no se puede añadir una cuenta'),
      findsNothing,
    );
  });
}
