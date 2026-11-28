import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';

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

  group('MembershipSubscription', () {
    MembershipSubscription sub(DateTime? paidUntil) => MembershipSubscription(
      state: MembershipState.active,
      amountCents: 1200,
      currency: 'EUR',
      autoRenew: true,
      paidUntil: paidUntil,
    );

    test('daysLeft counts calendar days against the given clock', () {
      expect(sub(inDays(165)).daysLeft(now), 165);
      expect(sub(inDays(0)).daysLeft(now), 0);
      expect(sub(null).daysLeft(now), isNull);
    });

    test('daysLeft is 0 and daysOverdue counts once it ended', () {
      final s = sub(inDays(-9));
      expect(s.daysLeft(now), 0);
      expect(s.daysOverdue(now), 9);
      expect(sub(inDays(5)).daysOverdue(now), 0);
    });

    test('fractionLeft stays between 0 and 1', () {
      expect(sub(inDays(365)).fractionLeft(now), 1);
      expect(sub(inDays(900)).fractionLeft(now), 1);
      expect(sub(inDays(-3)).fractionLeft(now), 0);
      expect(sub(null).fractionLeft(now), 0);
    });

    test('is equal by value', () {
      expect(sub(inDays(3)), sub(inDays(3)));
      expect(sub(inDays(3)), isNot(sub(inDays(4))));
    });
  });

  group('RenewalQuote.compute', () {
    RenewalQuote quote(DateTime? until) => RenewalQuote.compute(
      now: now,
      amountCents: 1200,
      currency: 'EUR',
      paidUntil: until,
    );

    test('renewing early never loses days', () {
      for (final left in [0, 1, 12, 100, 364, 365]) {
        final q = quote(inDays(left));
        final oldEnd = inDays(left);
        // The new year starts where the old one ends.
        expect(q.newPaidUntil, oldEnd.plusOneYear().dateOnly);
        expect(q.daysKept, left);
        // Total paid days from today >= remaining days + a full year.
        final total = q.newPaidUntil.difference(DateTime.utc(2026, 11, 28));
        expect(total.inDays, greaterThanOrEqualTo(left + 365));
      }
    });

    test('renewing after it expired starts today', () {
      final q = quote(inDays(-9));
      expect(q.newPaidUntil, DateTime.utc(2027, 11, 28));
      expect(q.daysKept, 0);
    });

    test('renewing with no paid year starts today', () {
      final q = quote(null);
      expect(q.newPaidUntil, DateTime.utc(2027, 11, 28));
      expect(q.currentPaidUntil, isNull);
    });
  });

  group('ClaudeSeat.nextCharge', () {
    test('is anchored to day 28 of the same month before it', () {
      expect(
        ClaudeSeat.nextCharge(DateTime(2026, 11, 3)),
        DateTime(2026, 11, 28),
      );
    });

    test('is today on day 28', () {
      expect(
        ClaudeSeat.nextCharge(DateTime(2026, 11, 28)),
        DateTime(2026, 11, 28),
      );
    });

    test('moves to next month after day 28, also across the year', () {
      expect(
        ClaudeSeat.nextCharge(DateTime(2026, 11, 29)),
        DateTime(2026, 12, 28),
      );
      expect(
        ClaudeSeat.nextCharge(DateTime(2026, 12, 31)),
        DateTime(2027, 1, 28),
      );
    });
  });

  group('small entities', () {
    test('ClaudeSeatState helpers', () {
      expect(ClaudeSeatState.none.canRequest, isTrue);
      expect(ClaudeSeatState.cancelled.canRequest, isTrue);
      expect(ClaudeSeatState.active.canRequest, isFalse);
      expect(ClaudeSeatState.cancelling.hasSeat, isTrue);
      expect(ClaudeSeatState.requested.hasSeat, isFalse);
    });

    test('ProgrammeCapacity', () {
      const full = ProgrammeCapacity(free: 0, total: 20);
      expect(full.isFull, isTrue);
      expect(const ProgrammeCapacity(free: 4, total: 20).taken, 16);
    });

    test('MemberRole', () {
      expect(MemberRole.visitor.isMember, isFalse);
      expect(MemberRole.socio.isMember, isTrue);
      expect(MemberRole.junta.isBoard, isTrue);
    });
  });
}
