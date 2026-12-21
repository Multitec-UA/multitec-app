import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  group('ServicesRemoteDataSource', () {
    test('reads /v1/minecraft, /v1/services/apps and highlights', () async {
      final api = apiWith({
        '/v1/minecraft': {'online': true},
        '/v1/services/apps': {
          'apps': [
            {'name': 'app', 'url': 'https://app.org'},
          ],
        },
        '/v1/services/highlights': {'library_books': 5},
      });
      final ds = ServicesRemoteDataSource(api);
      expect((await ds.getMinecraftStatus()).online, isTrue);
      expect((await ds.getCloudApps()).single.name, 'app');
      expect((await ds.getHighlights()).libraryBooks, 5);
      verify(() => api.get<dynamic>('/v1/minecraft')).called(1);
      verify(() => api.get<dynamic>('/v1/services/apps')).called(1);
      verify(() => api.get<dynamic>('/v1/services/highlights')).called(1);
    });

    test('allowing or removing an address is refused', () async {
      final api = MockNetworkService();
      final ds = ServicesRemoteDataSource(api);
      final notAvailable = throwsA(
        isA<ApiRefusal>().having((r) => r.code, 'code', 'not_available'),
      );
      await expectLater(ds.allowMyIp(), notAvailable);
      await expectLater(ds.removeAllowedIp('a'), notAvailable);
      verifyZeroInteractions(api);
    });
  });

  group('ServicesMockDataSource', () {
    DateTime clock() => DateTime(2026, 11, 28, 10);

    test('two addresses; this connection is added once', () async {
      final ds = ServicesMockDataSource(clock);
      final before = (await ds.getMinecraftStatus()).toDomain();
      expect(before.myAllowedIps.length, 2);
      expect(before.currentIpAllowed, isFalse);
      expect(before.accessUntil, DateTime(2027, 10, 6));
      final after = (await ds.allowMyIp()).toDomain();
      expect(after.myAllowedIps.last.label, 'Esta conexión');
      expect(after.currentIpAllowed, isTrue);
      expect((await ds.allowMyIp()).addresses.length, 3);
      final removed = (await ds.removeAllowedIp('ip-1')).toDomain();
      expect(removed.myAllowedIps.map((i) => i.id), isNot(contains('ip-1')));
    });
  });
}
