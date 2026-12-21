import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';

void main() {
  group('breakpoints', () {
    test('one helper decides the size class', () {
      expect(mtSizeFor(390), MtSize.phone);
      expect(mtSizeFor(599), MtSize.phone);
      expect(mtSizeFor(600), MtSize.tablet);
      expect(mtSizeFor(1023), MtSize.tablet);
      expect(mtSizeFor(1024), MtSize.desktopS);
      expect(mtSizeFor(1279), MtSize.desktopS);
      expect(mtSizeFor(1280), MtSize.desktopM);
      expect(mtSizeFor(1599), MtSize.desktopM);
      expect(mtSizeFor(1600), MtSize.desktopL);
      expect(mtSizeFor(2560), MtSize.desktopL);
    });

    test('the 12-column grid adds up: 7 + 5 and 3 x 4 fill 1128', () {
      expect(mtSpanWidth(1128, 12), closeTo(1128, 0.01));
      expect(mtSpanWidth(1128, 1), closeTo(72, 0.01));
      expect(mtSpanWidth(1128, 8), closeTo(MtLayout.readingWidth, 0.01));
      expect(
        mtSpanWidth(1128, 7) + 24 + mtSpanWidth(1128, 5),
        closeTo(1128, 0.01),
      );
    });
  });
}
