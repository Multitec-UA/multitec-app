import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/screens/not_found_screen.dart';

import '../../helpers/pump_mt.dart';

void main() {
  group('tokens', () {
    test('a dark card has its own fill, one step above the page', () {
      expect(MtColors.dark.inkRaised, isNot(MtColors.dark.ink));
      expect(
        MtColors.dark.inkRaised.computeLuminance(),
        greaterThan(MtColors.dark.ink.computeLuminance()),
      );
    });

    test('a dark sunken fill differs from the card and from the page', () {
      expect(MtColors.dark.sunkenFill, isNot(MtColors.dark.inkRaised));
      expect(MtColors.dark.sunkenFill, isNot(MtColors.dark.ink));
    });

    test('an icon on a grey hexagon is never the dark red of a button', () {
      expect(MtColors.dark.onStateOff, isNot(MtColors.dark.onAccent));
      expect(MtColors.light.onStateOff, MtPalette.blanco);
      final mid = MtColors.light.lerp(MtColors.dark, 1);
      expect(mid.onStateOff, MtColors.dark.onStateOff);
      expect(
        MtColors.dark.copyWith(onStateOff: MtPalette.rojo).onStateOff,
        MtPalette.rojo,
      );
    });
  });

  group('brand', () {
    test('the icon asset is in the bundle folder', () {
      expect(File(MtBrandIcon.asset).existsSync(), isTrue);
    });

    testWidgets('the brand shows the icon asset and the name', (tester) async {
      await tester.pumpMt(const Scaffold(body: MtBrand()));
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, MtBrandIcon.asset);
      expect(find.text('MULTITEC'), findsOneWidget);
    });
  });

  group('one way to build each part', () {
    testWidgets('a group of rows opens with the section title', (tester) async {
      await tester.pumpMt(
        const Scaffold(
          body: MtGroup(
            title: 'Google',
            count: 5,
            children: [MtListRow(title: 'Drive', last: true)],
          ),
        ),
      );
      expect(find.byType(MtSectionTitle), findsOneWidget);
      expect(find.text('GOOGLE'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('the selected filter is filled with the text colour', (
      tester,
    ) async {
      int? picked;
      await tester.pumpMt(
        Scaffold(
          body: MtFilterBar<int>(
            options: const [(0, 'Todo'), (1, 'Talleres')],
            selected: 0,
            onSelected: (v) => picked = v,
          ),
        ),
      );
      Color? fill(String label) {
        final box = tester.widget<Container>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Container))
              .first,
        );
        return (box.decoration! as BoxDecoration).color;
      }

      expect(fill('Todo'), MtColors.light.text);
      expect(fill('Talleres'), MtColors.light.inkRaised);
      await tester.tap(find.text('Talleres'));
      expect(picked, 1);
    });

    testWidgets('the not-found page has no bar and says it once', (
      tester,
    ) async {
      await tester.pumpMt(const NotFoundScreen());
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Página no encontrada'), findsOneWidget);
      expect(find.text('Ir al inicio'), findsOneWidget);
    });
  });
}
