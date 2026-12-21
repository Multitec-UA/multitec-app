import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/layout/mt_page_head.dart';

import '../../../../helpers/sized_app.dart';

/// Since Flutter 3.47, `Semantics(header: true)` no longer marks a heading on
/// Android and iOS: screen readers only see `headingLevel`. A page or modal
/// title is level 1, a section inside it level 2.
int? headingLevelOf(WidgetTester tester, String text) =>
    tester.getSemantics(find.text(text)).getSemanticsData().headingLevel;

void main() {
  testWidgets('a page title is a level 1 heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpInApp(tester, const Scaffold(body: MtPageTitle('Agenda')));
    expect(headingLevelOf(tester, 'AGENDA'), 1);
    semantics.dispose();
  });

  testWidgets('a desktop page head title is a level 1 heading', (tester) async {
    final semantics = tester.ensureSemantics();
    size(tester, 1280, 800);
    await pumpInApp(tester, const Scaffold(body: MtPageHead(title: 'Planes')));
    expect(headingLevelOf(tester, 'PLANES'), 1);
    semantics.dispose();
  });

  testWidgets('a section title is a level 2 heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpInApp(tester, const Scaffold(body: MtSectionTitle('Próximos')));
    expect(headingLevelOf(tester, 'PRÓXIMOS'), 2);
    semantics.dispose();
  });
}
