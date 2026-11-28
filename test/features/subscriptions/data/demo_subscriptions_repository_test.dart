import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

void main() {
  final now = DateTime(2026, 11, 28, 10);
  late DemoScenarioStore store;
  late DemoSubscriptionsRepository repo;

  setUp(() {
    store = DemoScenarioStore();
    repo = DemoSubscriptionsRepository(store, () => now);
  });

  tearDown(() => repo.dispose());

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

  test('claude seat follows the scenario and charges on day 28', () async {
    final seat = (await repo.getClaudeSeat()).tryGetSuccess()!;
    expect(seat.state, ClaudeSeatState.active);
    expect(seat.nextChargeAt, DateTime(2026, 11, 28));
    expect(seat.capacity.free, 23);
    expect(seat.capacity.total, 150);
    store.value = DemoScenario.notMember;
    expect(
      (await repo.getClaudeSeat()).tryGetSuccess()!.state,
      ClaudeSeatState.none,
    );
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

  test('requesting and cancelling a seat changes its state', () async {
    store.value = DemoScenario.notMember;
    final url = (await repo.requestClaudeSeat(
      ClaudeTier.premium,
    )).tryGetSuccess();
    expect(url, isNotNull);
    var seat = (await repo.getClaudeSeat()).tryGetSuccess()!;
    expect(seat.state, ClaudeSeatState.requested);
    expect(seat.tier, ClaudeTier.premium);
    store.value = DemoScenario.active;
    await repo.cancelClaudeSeat();
    seat = (await repo.getClaudeSeat()).tryGetSuccess()!;
    expect(seat.state, ClaudeSeatState.cancelling);
    expect(seat.accessUntil, isNotNull);
  });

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
