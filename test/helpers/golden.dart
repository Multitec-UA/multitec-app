import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Golden baselines are made on Linux, where CI runs the suite: Flutter draws
/// text slightly differently on each platform, so a baseline from macOS fails
/// there. See "Golden tests are Linux baselines" in the README.
///
/// Every golden test file starts with `@Tags(['golden'])`, so a Mac can run
/// the rest with `fvm flutter test --exclude-tags golden`.

/// The baseline of [name] in [brightness]: `goldens/<name>_<light|dark>.png`,
/// next to the test.
String goldenFile(String name, Brightness brightness) =>
    'goldens/${name}_${brightness.name}.png';

/// Decodes every image on screen before a golden is captured, then settles.
///
/// Images decode outside the test's fake clock, so without this a photo may
/// or may not be drawn when the baseline is taken, and the result changes
/// from one machine to another. Two passes cover an image whose error
/// builder shows another image (a network photo that falls back to an asset).
Future<void> loadImages(WidgetTester tester) async {
  for (var pass = 0; pass < 2; pass++) {
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate().toList()) {
        final image = element.widget as Image;
        await precacheImage(image.image, element, onError: (_, _) {});
      }
    });
    await tester.pumpAndSettle();
  }
}
