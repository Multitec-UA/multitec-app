import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';

void main() {
  group('desktop', () {
    // Round D3 (DESIGN-V2 decision 4): from 1024 px the side rail and
    // columns take over; the centred column stays for 721 to 1023 px.
    testWidgets('a 900 px window shows one centred 600 px column', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late double seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: themeLight,
          builder: (context, child) => MtWideFrame(child: child!),
          home: Builder(
            builder: (context) {
              seen = MediaQuery.sizeOf(context).width;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      expect(seen, MtWideFrame.columnWidth);
      expect(
        tester.getSize(find.byType(Scaffold)).width,
        MtWideFrame.columnWidth,
      );
      expect(tester.getCenter(find.byType(Scaffold)).dx, 450);
    });

    testWidgets('a 1280 px window is the desktop layout, full width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late double seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: themeLight,
          builder: (context, child) => MtWideFrame(child: child!),
          home: Builder(
            builder: (context) {
              seen = MediaQuery.sizeOf(context).width;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );
      expect(seen, 1280);
    });

    test('the theme keeps the 44 px touch size on desktop', () {
      expect(themeLight.visualDensity, VisualDensity.standard);
      expect(themeDark.materialTapTargetSize, MaterialTapTargetSize.padded);
    });
  });
}
