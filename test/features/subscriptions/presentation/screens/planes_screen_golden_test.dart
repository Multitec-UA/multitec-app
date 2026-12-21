@Tags(['golden'])
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../../../helpers/golden.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Planes, active member, ${brightness.name}', (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      await tester.pumpMt(
        PlanesScreen(
          nav: PlanesNavigation.none(),
          claudeNav: ClaudeNav.none(),
          clock: testClock,
        ),
        brightness: brightness,
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider<AgendaCubit>(create: (_) => demoAgendaCubit()),
          BlocProvider<AnnouncementsCubit>(
            create: (_) => demoAnnouncementsCubit(),
          ),
        ],
      );
      await tester.pumpAndSettle();
      await loadImages(tester);

      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile(goldenFile('planes_screen', brightness)),
      );
    });
  }
}
