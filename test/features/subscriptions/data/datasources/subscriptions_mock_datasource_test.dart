import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

import '../../../../helpers/demo_subscriptions.dart';

void main() {
  final now = DateTime(2026, 11, 28, 10);
  late DemoScenarioStore store;
  late DemoSubscriptionsRepo repo;

  setUp(() {
    store = DemoScenarioStore();
    repo = DemoSubscriptionsRepo(store, () => now);
  });

  tearDown(() => repo.dispose());

  group('the data source itself', () {
    late SubscriptionsMockDataSource ds;
    setUp(() => ds = repo.dataSource);

    test('is a drop-in for the remote data source', () {
      expect(ds, isA<SubscriptionsMockDataSource>());
    });

    test('a visitor scenario asks for the application, not the fee', () async {
      store.value = DemoScenario.applicationRejected;
      expect((await ds.getMe()).role, MemberRole.visitor);
      expect((await ds.getMembershipApplication()).state, 'rejected');
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.application, ApplicationOutcome.rejected);
    });

    test('pending approval: 36 hours left and one invoice', () async {
      store.value = DemoScenario.pendingApproval;
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.application, ApplicationOutcome.pending);
      expect(m.applicationHoursLeft, 36);
      expect(m.invoices.single.id, 'in_demo_new');
      expect(m.startedAt, DateTime.utc(2026, 11, 27));
    });

    test('cancel remembers the reason', () async {
      await repo.cancel(reason: CancelReason.notUsing);
      expect(repo.lastCancelReason, CancelReason.notUsing);
      await repo.cancel();
      expect(repo.lastCancelReason, isNull);
    });

    test('waitlist is remembered', () async {
      expect(ds.waitlisted, isFalse);
      expect((await repo.joinClaudeWaitlist()).isSuccess(), isTrue);
      expect(ds.waitlisted, isTrue);
    });

    test('a Claude account can be cancelled and kept again', () async {
      var c = (await repo.getClaudeAccounts()).tryGetSuccess()!;
      expect(c.byId('sub_demoE2')?.state, ClaudeAccountState.active);
      expect(
        (await repo.cancelClaudeAccount('sub_demoE2')).isSuccess(),
        isTrue,
      );
      c = (await repo.getClaudeAccounts()).tryGetSuccess()!;
      expect(c.byId('sub_demoE2')?.state, ClaudeAccountState.cancelling);
      await repo.resumeClaudeAccount('sub_demoE2');
      c = (await repo.getClaudeAccounts()).tryGetSuccess()!;
      expect(c.byId('sub_demoE2')?.state, ClaudeAccountState.active);
    });

    test('a Claude state asked for at start-up wins over the scenario', () {
      final forced = SubscriptionsMockDataSource(
        store,
        () => now,
        claude: DemoClaude.oneEnds,
      );
      addTearDown(forced.dispose);
      expect(forced.claudeDemo.kind, DemoClaude.oneEnds);
      store.value = DemoScenario.programmeFull;
      expect(forced.claudeDemo.kind, DemoClaude.oneEnds);
    });

    test('the demo picture shows unless start-up asked for none', () async {
      final none = SubscriptionsMockDataSource(
        store,
        () => now,
        showPhoto: false,
      );
      addTearDown(none.dispose);
      expect((await none.getMe()).photoUrl, isNull);
      expect(
        (await repo.dataSource.getMe()).photoUrl,
        'asset:assets/pngs/avatar_demo.png',
      );
    });

    test('the Claude state follows the scenario', () async {
      store.value = DemoScenario.programmeFull;
      expect(repo.claudeDemo.kind, DemoClaude.full);
      final c = (await repo.getClaudeAccounts()).tryGetSuccess()!;
      expect(c.addBlocked, ClaudeAddBlocked.programmeFull);
      expect(c.capacityFree, 0);
    });

    test('add goes to the seats page on the chosen tier', () async {
      final uri = (await repo.addClaudeAccount(
        ClaudeTier.premium,
      )).tryGetSuccess();
      expect(
        uri.toString(),
        'https://claude.multitecua.com/?lang=es&tier=premium',
      );
    });

    test('the profile is the demo member', () async {
      final p = (await repo.getProfile()).tryGetSuccess()!;
      expect(p.fullName, 'Lucía Martín');
      expect(p.memberNumber, 1042);
      expect(p.photoUrl, 'asset:assets/pngs/avatar_demo.png');
      expect(p.changePhotoUrl, 'https://myaccount.google.com/personal-info');
    });
  });

  const expectedState = {
    DemoScenario.active: MembershipState.active,
    DemoScenario.junta: MembershipState.active,
    DemoScenario.expiring: MembershipState.expiring,
    DemoScenario.expired: MembershipState.expired,
    DemoScenario.pendingApproval: MembershipState.pendingApproval,
    DemoScenario.noAutoRenew: MembershipState.noAutoRenew,
    DemoScenario.notMember: MembershipState.notMember,
    DemoScenario.feePaymentFailed: MembershipState.paymentFailed,
    DemoScenario.seatPaymentFailed: MembershipState.active,
    DemoScenario.programmeFull: MembershipState.active,
    DemoScenario.applicationRejected: MembershipState.notMember,
    DemoScenario.applicationRefunded: MembershipState.notMember,
  };

  test('every scenario is covered by the table above', () {
    expect(expectedState.keys.toSet(), DemoScenario.values.toSet());
  });

  for (final entry in expectedState.entries) {
    test('scenario ${entry.key.name} gives ${entry.value.name}', () async {
      store.value = entry.key;
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, entry.value);
    });
  }

  test('active: 165 days left, paid until a fixed date, 2 invoices', () async {
    final m = (await repo.getMembership()).tryGetSuccess()!;
    expect(m.daysLeft(now), 165);
    expect(m.paidUntil, DateTime.utc(2027, 5, 12));
    expect(m.invoices, hasLength(2));
    expect(m.lastPayment, m.invoices.first);
    expect(m.nextChargeAt, m.paidUntil);
  });

  test('expiring has no next charge because it will not renew', () async {
    store.value = DemoScenario.expiring;
    final m = (await repo.getMembership()).tryGetSuccess()!;
    expect(m.autoRenew, isFalse);
    expect(m.nextChargeAt, isNull);
    expect(m.daysLeft(now), 12);
  });

  test('profile: visitor, socio and junta', () async {
    store.value = DemoScenario.notMember;
    var p = (await repo.getProfile()).tryGetSuccess()!;
    expect(p.role, MemberRole.visitor);
    expect(p.memberNumber, isNull);
    store.value = DemoScenario.junta;
    p = (await repo.getProfile()).tryGetSuccess()!;
    expect(p.role, MemberRole.junta);
    expect(p.emailDomain, 'multitecua.com');
    expect(p.firstName, isNotEmpty);
  });

  test('quote keeps the remaining days', () async {
    final q = (await repo.quoteRenewal()).tryGetSuccess()!;
    expect(q.daysKept, 165);
    expect(q.newPaidUntil, DateTime.utc(2028, 5, 12));
    expect(q.amountCents, 1200);
  });

  test(
    'cancel turns automatic renewal off until the scenario changes',
    () async {
      expect((await repo.cancel()).tryGetSuccess(), isNull);
      var m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.noAutoRenew);
      store.value = DemoScenario.expired;
      store.value = DemoScenario.active;
      m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.active);
    },
  );

  test('cancellation preview ends on the paid-until date', () async {
    final p = (await repo.previewCancellation()).tryGetSuccess()!;
    expect(p.accessUntil, DateTime.utc(2027, 5, 12));
    expect(p.kept, isNotEmpty);
    expect(p.lost, isNotEmpty);
  });

  test('urls are returned for renew, portal and join', () async {
    expect((await repo.startRenewal()).isSuccess(), isTrue);
    expect((await repo.openBillingPortal()).isSuccess(), isTrue);
    expect((await repo.joinUrl()).isSuccess(), isTrue);
  });
}
