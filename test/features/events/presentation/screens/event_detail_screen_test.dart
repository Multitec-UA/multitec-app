import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/events/presentation/widgets/agenda_desktop.dart';

import '../../../../helpers/fixed_events.dart';
import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

void main() {
  // R5-desktop 3: a top rule under the photo on the event page.
  testWidgets('event page: no rule under the photo; the pane keeps both', (
    tester,
  ) async {
    final cubit = AgendaCubit(DemoEventsRepo(testClock), testClock);
    addTearDown(cubit.close);
    await cubit.load();
    final e = cubit.state.visible.first;
    Border factsBorder() {
      final box = tester.widget<Container>(
        find
            .ancestor(
              of: find.byType(Wrap),
              matching: find.descendant(
                of: find.byType(EventDetailPanel),
                matching: find.byType(Container),
              ),
            )
            .first,
      );
      return (box.decoration! as BoxDecoration).border! as Border;
    }

    size(tester, 1280, 1200);
    await tester.pumpWidget(
      BlocProvider<AgendaCubit>.value(
        value: cubit,
        child: app(EventDetailScreen(eventId: e.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(factsBorder().top, BorderSide.none);
    expect(factsBorder().bottom, isNot(BorderSide.none));

    await tester.pumpWidget(
      BlocProvider<AgendaCubit>.value(
        value: cubit,
        child: app(
          Scaffold(
            body: AgendaScreen(onOpenEvent: (_) {}, clock: testClock),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(factsBorder().top, isNot(BorderSide.none));
    expect(factsBorder().bottom, isNot(BorderSide.none));
  });
  group('events', () {
    testWidgets('event detail hides the attendees line when unknown', (
      tester,
    ) async {
      final cubit = AgendaCubit(
        FixedEventsRepo([testEvent('x', DateTime(2026, 12, 6), allDay: true)]),
        testClock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const EventDetailScreen(eventId: 'x'),
        providers: [BlocProvider<AgendaCubit>.value(value: cubit)],
      );
      expect(find.textContaining('apuntad'), findsNothing);
      expect(find.textContaining('00:00'), findsNothing);
    });
  });
}
