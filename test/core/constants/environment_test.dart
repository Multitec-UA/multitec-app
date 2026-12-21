import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/constants/environment.dart';

String? resolve({
  bool isWeb = false,
  bool webIap = false,
  bool demo = false,
  String defined = '',
  String origin = 'https://app.multitecua.com',
}) => Environment.resolveApiBaseUrl(
  isWeb: isWeb,
  webIap: webIap,
  demo: demo,
  defined: defined,
  origin: origin,
);

void main() {
  group('member API or demo data', () {
    test('Android/iOS production build with no define: the api host', () {
      expect(resolve(), 'https://api.multitecua.com/api');
      expect(Environment.nativeApiBaseUrl, 'https://api.multitecua.com/api');
    });

    test('a phone build is never demo unless MT_DEMO asks for it', () {
      for (final defined in ['', 'https://staging.example/api']) {
        expect(resolve(defined: defined), isNotNull);
      }
      expect(resolve(demo: true), isNull);
      expect(resolve(demo: true, defined: 'https://x/api'), isNull);
    });

    test('MT_API_BASE_URL wins on a phone', () {
      expect(
        resolve(defined: 'https://staging.example/api'),
        'https://staging.example/api',
      );
    });

    test('web behind IAP: same origin, whatever else is set', () {
      expect(
        resolve(isWeb: true, webIap: true),
        'https://app.multitecua.com/api',
      );
      expect(
        resolve(isWeb: true, webIap: true, defined: 'https://other/api'),
        'https://app.multitecua.com/api',
      );
    });

    test('plain web build without an address: demo, as before', () {
      expect(resolve(isWeb: true), isNull);
      expect(resolve(isWeb: true, defined: 'https://x/api'), 'https://x/api');
    });

    test('the test run itself (no defines, not web) uses the API', () {
      expect(Environment.hasMtApi, isTrue);
      expect(Environment.apiBaseUrl, Environment.nativeApiBaseUrl);
    });
  });

  test('the demo switch only exists in demo mode', () {
    // Tests run without --dart-define=MT_DEMO, so release behaviour applies.
    expect(const bool.fromEnvironment('MT_DEMO'), isFalse);
  });
}
