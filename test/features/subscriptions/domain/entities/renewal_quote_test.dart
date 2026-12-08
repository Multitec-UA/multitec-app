import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);
  DateTime inDays(int d) => DateTime(2026, 11, 28).add(Duration(days: d));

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
}
