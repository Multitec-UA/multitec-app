import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('mocks nothing by default', () {
      const config = AppConfig();

      expect(config.mocks, isEmpty);
      expect(config.activeMocks(releaseMode: false), isEmpty);
    });

    test('outside release it mocks exactly what the entrypoint asked', () {
      const config = AppConfig(mocks: {MockTarget.auth});

      expect(config.activeMocks(releaseMode: false), {MockTarget.auth});
    });

    test('a release build never mocks, whatever the entrypoint asked', () {
      const config = AppConfig(mocks: {MockTarget.auth, MockTarget.schedule});

      expect(config.activeMocks(releaseMode: true), isEmpty);
    });
  });
}
