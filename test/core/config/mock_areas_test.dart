import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/config/mock_areas.dart';

void main() {
  Set<MockArea> resolve({
    bool release = false,
    bool webIap = false,
    bool demo = false,
    bool hasApi = true,
    String requested = '',
  }) => resolveMockAreas(
    release: release,
    webIap: webIap,
    demo: demo,
    hasApi: hasApi,
    requested: requested,
  );

  group('MockArea.parse', () {
    test('reads a comma-separated list of area names', () {
      expect(MockArea.parse('events, links'), {
        MockArea.events,
        MockArea.links,
      });
    });

    test('is empty for an empty value', () {
      expect(MockArea.parse(''), isEmpty);
      expect(MockArea.parse(' , '), isEmpty);
    });

    test('"all" names every area', () {
      expect(MockArea.parse('all'), MockArea.values.toSet());
    });

    test('an unknown name fails at start-up instead of being ignored', () {
      expect(() => MockArea.parse('evnts'), throwsArgumentError);
    });
  });

  group('resolveMockAreas', () {
    test('the member API build mocks only the areas asked for', () {
      expect(resolve(requested: 'events'), {MockArea.events});
      expect(resolve(), isEmpty);
    });

    test('a release build never mocks part of the app', () {
      expect(resolve(release: true, requested: 'events,auth'), isEmpty);
    });

    test('the demo build mocks every area, in debug and in release', () {
      expect(resolve(demo: true, hasApi: false), MockArea.values.toSet());
      expect(
        resolve(demo: true, hasApi: false, release: true),
        MockArea.values.toSet(),
      );
    });

    test('without a member API every data area is demo data, '
        'and sign-in stays real', () {
      expect(resolve(hasApi: false), MockArea.dataAreas);
      expect(resolve(hasApi: false), isNot(contains(MockArea.auth)));
      expect(resolve(hasApi: false, release: true), MockArea.dataAreas);
    });

    test('the IAP web build never mocks', () {
      expect(resolve(webIap: true, requested: 'events'), isEmpty);
      expect(resolve(webIap: true, demo: true), isEmpty);
    });
  });
}
