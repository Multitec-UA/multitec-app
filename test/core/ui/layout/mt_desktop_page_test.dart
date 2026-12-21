import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';

import '../../../helpers/sized_app.dart';

void main() {
  group('MtDesktopPage', () {
    for (final w in [1024.0, 1280.0, 1440.0, 1920.0, 2560.0]) {
      testWidgets('column centred right of the rail at $w', (tester) async {
        size(tester, w, 900);
        const key = Key('column');
        await pumpInApp(
          tester,
          Scaffold(
            body: Row(
              children: [
                const SizedBox(width: MtLayout.railWidth),
                Expanded(
                  child: MtDesktopPage(
                    head: const MtPageHead(title: 'Planes', lede: 'Lede'),
                    body: Container(key: key, height: 2000),
                  ),
                ),
              ],
            ),
          ),
        );
        final r = tester.getRect(find.byKey(key));
        final left = r.left - MtLayout.railWidth;
        final right = w - r.right;
        expect((left - right).abs(), lessThanOrEqualTo(1));
        expect(r.width, lessThanOrEqualTo(MtLayout.maxContent));
        expect(left, greaterThanOrEqualTo(w < 1280 ? 32 : 48));
        // The scroll view is the whole area right of the rail.
        final scroll = tester.getRect(find.byType(Scrollable).first);
        expect(scroll.left, MtLayout.railWidth);
        expect(scroll.right, w);
        // Page title: 26 below 1280, 34 from 1280 (DK1-5, DK1-18).
        final title = tester.widget<Text>(find.text('PLANES'));
        expect(title.style!.fontSize, w < 1280 ? 26 : 34);
      });
    }
  });

  // R4-desktop 2 and 9: action rows sit at the END of the row; one button
  // keeps its own width.
  group('desktop action rows', () {
    Widget form(Widget bottom) => MtScreen(
      title: 'Cancelar cuota',
      bottom: bottom,
      children: const [SizedBox(height: 100)],
    );
    final two = MtBottomButtons(
      buttons: [
        FilledButton(onPressed: () {}, child: const Text('Mantener')),
        OutlinedButton(onPressed: () {}, child: const Text('Seguir')),
      ],
    );

    testWidgets('buttons end at the row edge, primary last', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(app(form(two)));
      final row = tester.getRect(find.byType(MtActionRow));
      final primary = tester.getRect(find.byType(FilledButton));
      final second = tester.getRect(find.byType(OutlinedButton));
      expect(primary.right, closeTo(row.right, 0.5));
      expect(second.right, lessThan(primary.left));
      expect(primary.height, 44);
      expect(second.width, greaterThanOrEqualTo(MtLayout.buttonMin));
    });

    testWidgets('one button: its own width, not 360', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(
        app(
          form(
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: () {}, child: const Text('Abrir')),
            ),
          ),
        ),
      );
      final b = tester.getRect(find.byType(FilledButton));
      expect(b.width, MtLayout.buttonMin);
      final row = tester.getRect(find.byType(MtActionRow));
      expect(b.right, closeTo(row.right, 0.5));
    });

    testWidgets('phone: unchanged, full width and stacked', (tester) async {
      size(tester, 390, 844);
      await tester.pumpWidget(app(form(two)));
      expect(find.byType(MtActionRow), findsNothing);
      expect(tester.getRect(find.byType(FilledButton)).width, 390 - 32);
    });
  });

  // R4-desktop 6: the title hangs from the top of the head.
  testWidgets('page title at the same y with or without lede and actions', (
    tester,
  ) async {
    size(tester, 1440, 900);
    Future<double> titleTop(MtPageHead head) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: MtDesktopPage(head: head, body: const SizedBox()),
          ),
        ),
      );
      return tester.getRect(find.text('AVISOS')).top;
    }

    final plain = await titleTop(const MtPageHead(title: 'Avisos'));
    final lede = await titleTop(
      const MtPageHead(title: 'Avisos', lede: 'Cobros y eventos.'),
    );
    final tall = await titleTop(
      MtPageHead(
        title: 'Avisos',
        actions: SizedBox(
          height: 120,
          child: MtBtn(label: 'Marcar', onPressed: () {}),
        ),
      ),
    );
    expect(lede, plain);
    expect(tall, plain);
  });

  // R4-desktop 13, R4-design 4: breadcrumb targets 44 tall.
  testWidgets('breadcrumb targets are 44 tall', (tester) async {
    size(tester, 1280, 800);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MtDesktopPage(
            head: MtPageHead(
              title: 'Mi cuota',
              crumbs: [
                MtCrumb('Planes', onTap: () {}),
                const MtCrumb('Mi cuota'),
              ],
              onBack: () {},
            ),
            body: const SizedBox(),
          ),
        ),
      ),
    );
    final back = tester.getSize(
      find.ancestor(
        of: find.byIcon(Icons.arrow_back),
        matching: find.byType(InkWell),
      ),
    );
    expect(back, const Size(44, 44));
    final crumb = tester.getSize(
      find.ancestor(of: find.text('Planes'), matching: find.byType(InkWell)),
    );
    expect(crumb.height, 44);
    expect(crumb.width, greaterThanOrEqualTo(44));
  });

  // R4-desktop 11: Tab finishes the left column before the right one.
  testWidgets('tab order goes column by column', (tester) async {
    size(tester, 1440, 900);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: MtGrid(
            spans: const [6, 6],
            children: [
              Column(
                children: [
                  TextButton(onPressed: () {}, child: const Text('L1')),
                  const SizedBox(height: 200),
                  TextButton(onPressed: () {}, child: const Text('L2')),
                ],
              ),
              Column(
                children: [
                  const SizedBox(height: 100),
                  TextButton(onPressed: () {}, child: const Text('R1')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final order = <String>[];
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final f = FocusManager.instance.primaryFocus!.context!;
      final btn = f.findAncestorWidgetOfExactType<TextButton>()!;
      order.add((btn.child! as Text).data!);
    }
    expect(order, ['L1', 'L2', 'R1']);
  });

  // R5-desktop 2: the back arrow sat 14 px in from the title edge.
  testWidgets('breadcrumb arrow on the title edge, hit box still 44', (
    tester,
  ) async {
    for (final w in [1024.0, 1280.0, 1440.0]) {
      size(tester, w, 800);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: MtDesktopPage(
              head: MtPageHead(
                title: 'Mi cuota',
                crumbs: [
                  MtCrumb('Planes', onTap: () {}),
                  const MtCrumb('Mi cuota'),
                ],
                onBack: () {},
              ),
              body: const SizedBox(),
            ),
          ),
        ),
      );
      // The Icon fills its 44 box and paints the 16 px glyph in the middle.
      final glyph = tester.getCenter(find.byIcon(Icons.arrow_back)).dx - 8;
      final title = tester.getRect(find.text('MI CUOTA'));
      expect(glyph, closeTo(title.left, 1), reason: '$w');
      final box = tester.getRect(
        find.ancestor(
          of: find.byIcon(Icons.arrow_back),
          matching: find.byType(InkWell),
        ),
      );
      expect(box.size, const Size(44, 44));
    }
  });
}
