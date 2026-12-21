import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/config/demo_options.dart';

void main() {
  group('DemoOptions.fromQuery', () {
    test('a demo build reads offline, theme and scenario', () {
      final demo = DemoOptions.fromQuery(const {
        'offline': '1',
        'theme': 'dark',
        'scenario': 'expiring',
      }, demoMode: true);

      expect(demo.enabled, isTrue);
      expect(demo.offline, isTrue);
      expect(demo.darkTheme, isTrue);
      expect(demo.scenario, 'expiring');
    });

    test('a demo build with no flags only turns the demo switch on', () {
      final demo = DemoOptions.fromQuery(const {}, demoMode: true);

      expect(demo.enabled, isTrue);
      expect(demo.offline, isFalse);
      expect(demo.darkTheme, isFalse);
      expect(demo.scenario, isNull);
    });

    test('only the exact values switch a flag on', () {
      final demo = DemoOptions.fromQuery(const {
        'offline': 'true',
        'theme': 'light',
      }, demoMode: true);

      expect(demo.offline, isFalse);
      expect(demo.darkTheme, isFalse);
    });

    test('a non-demo build ignores every flag', () {
      final demo = DemoOptions.fromQuery(const {
        'offline': '1',
        'theme': 'dark',
        'scenario': 'expiring',
        'step': 'done',
      }, demoMode: false);

      expect(demo, DemoOptions.off);
      expect(demo.enabled, isFalse);
      expect(demo.offline, isFalse);
      expect(demo.darkTheme, isFalse);
      expect(demo.scenario, isNull);
      expect(demo.stepOf(Uri.parse('/fee/cancel?step=done')), isNull);
    });
  });

  group('DemoOptions.stepOf', () {
    test('a demo build reads `?step=` from the route address', () {
      const demo = DemoOptions(enabled: true);

      expect(demo.stepOf(Uri.parse('/fee/cancel?step=done')), 'done');
      expect(demo.stepOf(Uri.parse('/fee/cancel?step=2')), '2');
      expect(demo.stepOf(Uri.parse('/fee/cancel')), isNull);
    });

    test('off: never a step', () {
      expect(DemoOptions.off.stepOf(Uri.parse('/fee/cancel?step=2')), isNull);
    });
  });
}
