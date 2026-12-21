import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('seat end date is the day before the charge', () {
    test('lastDay: charge on 28 Nov means the seat works until 27 Nov', () {
      expect(
        ClaudeSeat.lastDay(DateTime(2026, 11, 28)),
        DateTime(2026, 11, 27),
      );
    });

    test('endIfCancelled: before the charge day, the 27th of this month', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 20, 10), null),
        DateTime(2026, 11, 27),
      );
    });

    test('endIfCancelled: on the charge day, today is paid, so next 27th', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 28, 10), null),
        DateTime(2026, 12, 27),
      );
      expect(
        ClaudeSeat.endIfCancelled(
          DateTime(2026, 11, 28, 10),
          DateTime(2026, 11, 28),
        ),
        DateTime(2026, 12, 27),
      );
    });

    test('endIfCancelled: after the 28th, the 27th of next month', () {
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 11, 29, 10), null),
        DateTime(2026, 12, 27),
      );
      expect(
        ClaudeSeat.endIfCancelled(DateTime(2026, 12, 30, 10), null),
        DateTime(2027, 1, 27),
      );
    });

    testWidgets('a cancelling Claude account ends the day before its charge', (
      tester,
    ) async {
      final kit = TestKit(DemoScenario.expiring);
      addTearDown(kit.dispose);
      kit.repo.claudeDemo.kind = DemoClaude.oneEnds;
      await kit.subscriptions.load();
      await tester.pumpMt(
        Scaffold(
          body: PlanesScreen(
            nav: PlanesNavigation.none(),
            claudeNav: ClaudeNav.none(),
            clock: testClock,
            showNextUp: false,
          ),
        ),
        providers: [BlocProvider.value(value: kit.subscriptions)],
      );
      // Multitecua-Teams charges on the 26th: the account ends on the 25th.
      expect(find.textContaining('25\u00A0dic'), findsWidgets);
      expect(find.textContaining('26\u00A0dic'), findsNothing);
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
