import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_choose_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_tier_option.dart';

import '../../../../helpers/pump_context.dart';
import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';
import '../../../../helpers/web_visitor.dart';

/// An active member whose "add account" is blocked for [why].
class _Blocked extends DemoSubscriptionsRepo {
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

/// The Claude account actions on the same blocked repository.
ClaudeAccountsCubit blockedActions(ClaudeAddBlocked why) {
  final repo = _Blocked(why);
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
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

/// A member whose "add account" is blocked for [why] (or open when null).
class _Seats extends DemoSubscriptionsRepo {
  _Seats(this.why) : super(DemoScenarioStore(), testClock);

  final ClaudeAddBlocked? why;

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    final base = (await super.getClaudeAccounts()).tryGetSuccess()!;
    return Success(
      ClaudeAccounts(
        accounts: base.accounts,
        monthTotalCents: base.monthTotalCents,
        tiers: base.tiers,
        addBlocked: why,
        canAdd: why == null,
        nextWorkspace: why == null ? base.accounts.first.workspace : null,
        capacityFree: 100,
        capacityTotal: 150,
      ),
    );
  }
}

/// The Claude account actions on the same seats repository.
ClaudeAccountsCubit seatsActions(ClaudeAddBlocked? why) {
  final repo = _Seats(why);
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
}

Future<SubscriptionsCubit> seatsCubit(ClaudeAddBlocked? why) async {
  final repo = _Seats(why);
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

void main() {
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

  // R5-design 1: a blocked add kept the "Tipo de la cuenta nueva" heading
  // over nothing to choose.
  group('Blocked add: no "Tipo de la cuenta nueva" heading', () {
    for (final w in [390.0, 1280.0]) {
      for (final why in [
        ClaudeAddBlocked.allWorkspacesTaken,
        ClaudeAddBlocked.noWorkspace,
        ClaudeAddBlocked.programmeFull,
      ]) {
        testWidgets('${why.name} at $w', (tester) async {
          final subs = await seatsCubit(why);
          size(tester, w, 1200);
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: subs),
                BlocProvider.value(value: seatsActions(why)),
              ],
              child: app(const ClaudeChooseScreen()),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.textContaining('No se puede'), findsOneWidget);
          expect(find.text('Tipo de la cuenta nueva'), findsNothing);
          expect(find.text('TIPO DE LA CUENTA NUEVA'), findsNothing);
        });
      }
      testWidgets('open add keeps the heading at $w', (tester) async {
        final subs = await seatsCubit(null);
        size(tester, w, 1200);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: subs),
              BlocProvider.value(value: seatsActions(null)),
            ],
            child: app(const ClaudeChooseScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Tipo de la cuenta nueva').evaluate().length +
              find.text('TIPO DE LA CUENTA NUEVA').evaluate().length,
          1,
        );
      });
    }
  });

  // R2-functional 6: the button says where it goes; the note says the type
  // is picked again there.
  testWidgets('first account: continue on claude-seats, type named', (
    tester,
  ) async {
    late String button;
    late String note;
    await withContext(tester, (context) {
      button = AppLocalizations.of(context).clContinueSeats;
      note = AppLocalizations.of(context).clSeatsNote('Estándar', '9,67 €');
    });
    expect(button, 'Continuar en claude.multitecua.com');
    expect(note, contains('Estándar'));
    expect(note, isNot(contains('Se abre Stripe')));
  });

  // R3-design 2 / R3-functional 3: a visitor on the Claude screens reads
  // why and has a way on.
  group('Claude as a visitor', () {
    testWidgets('/seat/request: the reason and "Únete a Multitec"', (
      tester,
    ) async {
      final subs = await visitorCubit();
      var joined = 0;
      await tester.pumpMt(
        ClaudeChooseScreen(onJoin: () => joined++),
        providers: [
          BlocProvider.value(value: subs),
          BlocProvider.value(value: visitorActions()),
        ],
      );
      await tester.pump();
      expect(find.textContaining('No se puede pedir una cuenta.'), findsOne);
      expect(
        find.textContaining(
          'Las cuentas de Claude son para socios. Hazte socio primero.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Únete a Multitec'));
      expect(joined, 1);
    });
  });
}
