import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

import 'pump_mt.dart';

/// A domain account that is in no member feed, as `/me` answers it on the
/// web: role visitor, no name; `/claude/seats` says `not_member`.
class WebVisitorRepo extends DemoSubscriptionsRepo {
  WebVisitorRepo()
    : super(DemoScenarioStore(initial: DemoScenario.notMember), testClock);

  @override
  Future<Result<MemberProfile, Failure>> getProfile() async => const Success(
    MemberProfile(
      firstName: '',
      role: MemberRole.visitor,
      emailDomain: 'multitecua.com',
    ),
  );

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    final base = (await super.getClaudeAccounts()).tryGetSuccess()!;
    return Success(
      ClaudeAccounts(
        accounts: const [],
        tiers: base.tiers,
        addBlocked: ClaudeAddBlocked.notMember,
        capacityFree: 100,
        capacityTotal: 150,
      ),
    );
  }
}

/// The subscriptions cubit on a [WebVisitorRepo], loaded unless [load] is
/// false.
Future<SubscriptionsCubit> visitorCubit({bool load = true}) async {
  final repo = WebVisitorRepo();
  addTearDown(repo.dispose);
  final cubit = SubscriptionsCubit(
    getProfile: GetProfileUseCase(repo),
    getMembership: GetMembershipUseCase(repo),
    getClaudeAccounts: GetClaudeAccountsUseCase(repo),
    clock: testClock,
  );
  addTearDown(cubit.close);
  if (load) await cubit.load();
  return cubit;
}

/// The Claude account actions on the same visitor repository.
ClaudeAccountsCubit visitorActions() {
  final repo = WebVisitorRepo();
  addTearDown(repo.dispose);
  return claudeAccountsCubit(repo);
}
