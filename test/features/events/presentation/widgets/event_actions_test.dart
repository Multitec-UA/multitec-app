import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('flagged-off actions have no button', () {
    testWidgets('event: no RSVP without sign-up; generic link label', (
      tester,
    ) async {
      MtEvent ev({Uri? url}) => MtEvent(
        id: 'e',
        title: 'E',
        startsAt: testNow,
        category: EventCategory.talk,
        signupUrl: url,
      );
      await tester.pumpMt(
        ServerFeaturesScope(
          features: ServerFeatures.none(),
          child: Scaffold(
            body: Column(
              children: [
                EventRsvpButton(
                  event: ev(),
                  onToggle: () {},
                  onExternal: (_) {},
                ),
                EventRsvpButton(
                  event: ev(url: Uri.parse('https://example.org/e')),
                  onToggle: () {},
                  onExternal: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Apuntarme'), findsNothing);
      expect(find.text('Ver el evento'), findsOneWidget);
    });
  });
}
