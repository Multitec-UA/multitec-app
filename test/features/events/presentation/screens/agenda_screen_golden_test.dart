@Tags(['golden'])
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';

import '../../../../helpers/golden.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Agenda, demo events, ${brightness.name}', (tester) async {
      final cubit = agendaCubitOn(DemoEventsRepo(testClock));
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        Scaffold(
          body: AgendaScreen(onOpenEvent: (_) {}, clock: testClock),
        ),
        brightness: brightness,
        providers: [BlocProvider.value(value: cubit)],
      );
      await tester.pumpAndSettle();
      await loadImages(tester);

      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile(goldenFile('agenda_screen', brightness)),
      );
    });
  }
}
