import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/me/presentation/widgets/help_sheet.dart';

import '../../../../helpers/sized_app.dart';

void main() {
  // R4-desktop 12: the help dialog is 560 wide, its buttons carry no
  // leading icon (with them they needed 533 px and wrapped). The test font
  // draws every glyph 1 em wide, so one line is checked on the screenshot.
  testWidgets('help dialog: 560 wide, no leading icons', (tester) async {
    size(tester, 1280, 800);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showHelpSheet(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final dialog = tester.getRect(
      find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(dialog.width, 560);
    expect(find.byIcon(Icons.mail), findsNothing);
    expect(find.byIcon(Icons.menu_book), findsNothing);
    expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
  });
}
