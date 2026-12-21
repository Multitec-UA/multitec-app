import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/presentation/widgets/link_texts.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  // R2-10: one board link, one name and one icon everywhere.
  testWidgets('the Junta tab names the CMS like Servicios', (tester) async {
    final cms = QuickLink(
      id: 'cms',
      title: 'CMS de la web',
      url: Uri.parse('https://admin.multitecua.com'),
      category: QuickLinkCategory.board,
    );
    await tester.pumpMt(
      Scaffold(
        body: Builder(
          builder: (context) => Row(
            children: [Icon(linkIcon(cms)), Text(linkTexts(context, cms).$1)],
          ),
        ),
      ),
    );
    expect(find.text('Gestor de la web'), findsOneWidget);
    expect(find.text('CMS de la web'), findsNothing);
    expect(find.byIcon(Icons.edit), findsOneWidget);
  });
}
