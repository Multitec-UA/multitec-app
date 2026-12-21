import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fixed_events.dart';

void main() {
  group('events', () {
    test('a multi-day event is still on during its last day', () {
      final e = testEvent(
        'h',
        DateTime(2026, 11, 26),
        end: DateTime(2026, 12, 3),
        allDay: true,
      );
      expect(e.isPast(DateTime(2026, 12, 3, 20)), isFalse);
      expect(e.isPast(DateTime(2026, 12, 4, 0, 1)), isTrue);
    });
  });
}
