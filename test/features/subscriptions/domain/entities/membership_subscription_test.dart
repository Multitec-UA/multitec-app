import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);
  DateTime inDays(int d) => DateTime(2026, 11, 28).add(Duration(days: d));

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
}
