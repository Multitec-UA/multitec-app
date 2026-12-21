import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/router/app_router.dart'
    show normalizeLocation;

void main() {
  group('router', () {
    test('path aliases, trailing slash and old hash links', () {
      expect(normalizeLocation(Uri.parse('/')), '/planes');
      expect(normalizeLocation(Uri.parse('/fee/manage')), '/fee');
      expect(normalizeLocation(Uri.parse('/seat/cancel/')), '/seat/cancel');
      expect(normalizeLocation(Uri.parse('/agenda')), isNull);
      expect(
        normalizeLocation(Uri.parse('/'), legacyHash: '/seat/cancel'),
        '/seat/cancel',
      );
    });
  });
}
