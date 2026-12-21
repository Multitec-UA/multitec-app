@Tags(['golden'])
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';

import '../../../../helpers/golden.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Services, active member, ${brightness.name}', (tester) async {
      final kit = TestKit(DemoScenario.active);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = servicesCubitOn(
        DemoServicesRepo(testClock),
        DemoLinksRepo(),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        Scaffold(
          body: ServicesScreen(
            claudeNav: ClaudeNav.none(),
            showCloud: false,
            onMinecraft: () {},
            clock: testClock,
          ),
        ),
        brightness: brightness,
        providers: [
          BlocProvider.value(value: kit.subscriptions),
          BlocProvider.value(value: cubit),
        ],
      );
      await tester.pumpAndSettle();
      await loadImages(tester);

      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile(goldenFile('services_screen', brightness)),
      );
    });
  }
}
