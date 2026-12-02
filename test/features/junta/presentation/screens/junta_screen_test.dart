import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

/// The profile cannot load (every API call answers 503).
class _NoProfile extends DemoSubscriptionsRepo {
  _NoProfile() : super(DemoScenarioStore(), testClock);

  @override
  Future<Result<MemberProfile, Failure>> getProfile() async =>
      const Error(NetworkFailure());
}

void main() {
  group('Junta', () {
    Future<void> pumpJunta(
      WidgetTester tester,
      double w,
      SubscriptionsCubit subs, {
      bool load = true,
    }) async {
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
      addTearDown(cubit.close);
      if (load) await cubit.load();
      size(tester, w, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: subs),
          ],
          child: app(const Scaffold(body: JuntaScreen(clock: testClock))),
        ),
      );
      await tester.pumpAndSettle();
    }

    // R4-desktop 8, R4-design 2 and 3.
    testWidgets('desktop: the bar paints, the total once, the app names', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await pumpJunta(tester, 1440, kit.subscriptions);
      expect(find.text('cuentas de Claude en uso'), findsOneWidget);
      expect(find.textContaining('plazas'), findsNothing);
      final used = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == MtColors.light.accent,
      );
      expect(used, findsWidgets);
      final r = tester.getRect(used.first);
      expect(r.height, 8);
      expect(r.width, greaterThan(0));
      expect(find.text('Gestor de la web'), findsOneWidget);
      expect(find.text('CMS de la web'), findsNothing);
      expect(find.text('Cuentas libres y solicitudes'), findsOneWidget);
    });

    // R4-design 5.
    for (final w in [390.0, 1280.0]) {
      testWidgets('profile fails: "Reintentar", not a skeleton, at $w', (
        tester,
      ) async {
        final repo = _NoProfile();
        addTearDown(repo.dispose);
        final subs = SubscriptionsCubit(
          getProfile: GetProfileUseCase(repo),
          getMembership: GetMembershipUseCase(repo),
          getClaudeAccounts: GetClaudeAccountsUseCase(repo),
          clock: testClock,
        );
        addTearDown(subs.close);
        await subs.load();
        expect(subs.state.isError, isTrue);
        await pumpJunta(tester, w, subs, load: false);
        expect(find.byType(MtSkeleton), findsNothing);
        expect(find.text('Reintentar'), findsOneWidget);
      });
    }
  });

  group('Junta', () {
    // R2-functional 10: a visitor who types /board fires no /junta/* call.
    testWidgets('a visitor never loads the board data', (tester) async {
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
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
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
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
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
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
}
