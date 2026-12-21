import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/clock.dart';

void main() {
  group('CalendarDateX', () {
    test('daysSince counts whole calendar days, ignoring the time', () {
      final a = DateTime(2026, 11, 28, 23, 59);
      final b = DateTime(2026, 11, 20, 0, 1);
      expect(a.daysSince(b), 8);
      expect(b.daysSince(a), -8);
    });

    test('daysSince is not affected by a DST change', () {
      expect(DateTime(2026, 3, 30).daysSince(DateTime(2026, 3, 27)), 3);
      expect(DateTime(2026, 10, 27).daysSince(DateTime(2026, 10, 24)), 3);
    });

    test('plusOneYear moves 29 February to 28 February', () {
      expect(DateTime(2028, 2, 29).plusOneYear(), DateTime(2029, 2, 28));
      expect(DateTime(2026, 6, 15).plusOneYear(), DateTime(2027, 6, 15));
    });
  });

  test('Clock helper counts calendar days', () {
    // The feed's 2027-08-23 against 29 Nov 2026 at 14:00: 267, not 266.
    expect(DateTime(2027, 8, 23).daysSince(DateTime(2026, 11, 29, 14)), 267);
  });
}
