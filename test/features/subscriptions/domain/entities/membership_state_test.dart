import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);
  DateTime inDays(int d) => DateTime(2026, 11, 28).add(Duration(days: d));

  MembershipState derive({
    DateTime? paidUntil,
    bool autoRenew = true,
    bool isMember = true,
    bool pending = false,
  }) => MembershipState.derive(
    now: now,
    isMember: isMember,
    autoRenew: autoRenew,
    paidUntil: paidUntil,
    pendingApproval: pending,
  );

  group('MembershipState.derive', () {
    test('active when paid and renewing by itself', () {
      expect(derive(paidUntil: inDays(10)), MembershipState.active);
      expect(derive(paidUntil: inDays(300)), MembershipState.active);
    });

    test('expiring at exactly 30 days, not at 31, when not renewing', () {
      expect(
        derive(paidUntil: inDays(30), autoRenew: false),
        MembershipState.expiring,
      );
      expect(
        derive(paidUntil: inDays(31), autoRenew: false),
        MembershipState.noAutoRenew,
      );
      expect(
        derive(paidUntil: inDays(0), autoRenew: false),
        MembershipState.expiring,
      );
    });

    test('expired the day after the paid year ends', () {
      expect(derive(paidUntil: inDays(-1)), MembershipState.expired);
      expect(
        derive(paidUntil: inDays(-1), autoRenew: false),
        MembershipState.expired,
      );
    });

    test('pending approval wins over everything', () {
      expect(derive(pending: true), MembershipState.pendingApproval);
      expect(
        derive(pending: true, paidUntil: inDays(-5)),
        MembershipState.pendingApproval,
      );
    });

    test('visitor without a paid year is not a member', () {
      expect(derive(isMember: false), MembershipState.notMember);
    });

    test('member without a paid year counts as expired', () {
      expect(derive(), MembershipState.expired);
    });

    test('canRenew and grantsAccess agree with the state', () {
      expect(MembershipState.expiring.canRenew, isTrue);
      expect(MembershipState.active.canRenew, isFalse);
      expect(MembershipState.expired.grantsAccess, isFalse);
      expect(MembershipState.noAutoRenew.grantsAccess, isTrue);
    });
  });
}
