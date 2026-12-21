import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

import '../../../../helpers/sized_app.dart';

void main() {
  // R4-desktop 10: no second 26 px uppercase heading under the page title.
  testWidgets('MtPageTitle: a 20 px heading on a desktop only', (tester) async {
    const screen = MtScreen(
      title: 'Renovar',
      children: [MtPageTitle('Nada que hacer')],
    );
    size(tester, 1440, 900);
    await tester.pumpWidget(app(screen));
    final t = tester.widget<Text>(find.text('Nada que hacer'));
    expect(t.style!.fontSize, MtFontSize.md);
    expect(find.text('NADA QUE HACER'), findsNothing);
    size(tester, 390, 844);
    await tester.pumpWidget(app(screen));
    expect(find.text('NADA QUE HACER'), findsOneWidget);
  });
}
