import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/dtos/services_dtos.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';

import '../../../../helpers/mt_api_mock.dart';

class MockServicesDataSource extends Mock implements ServicesRemoteDataSource {}

void main() {
  late MockServicesDataSource ds;
  late ServicesRepositoryImpl repo;

  setUp(() {
    ds = MockServicesDataSource();
    repo = ServicesRepositoryImpl(ds);
  });

  test('maps minecraft, apps and highlights', () async {
    when(ds.getMinecraftStatus).thenAnswer(
      (_) async => const MinecraftDto(online: true, version: '26.3'),
    );
    when(ds.getCloudApps).thenAnswer(
      (_) async => [const CloudAppDto(name: 'app', url: 'https://app.org')],
    );
    when(
      ds.getHighlights,
    ).thenAnswer((_) async => const ServiceHighlightsDto(libraryBooks: 7));
    expect((await repo.getMinecraftStatus()).tryGetSuccess()!.version, '26.3');
    expect((await repo.getCloudApps()).tryGetSuccess()!.single.name, 'app');
    expect((await repo.getHighlights()).tryGetSuccess()!.libraryBooks, 7);
  });

  test('refusals keep their code', () async {
    when(
      () => ds.allowMyIp(label: any(named: 'label')),
    ).thenThrow(ApiRefusal('ip_limit'));
    when(() => ds.removeAllowedIp('a')).thenThrow(ApiRefusal('not_available'));
    final allow = (await repo.allowMyIp()).tryGetError();
    expect(allow, isA<AppFailure>());
    expect(allow?.code, 'ip_limit');
    expect(
      (await repo.removeAllowedIp('a')).tryGetError()?.code,
      'not_available',
    );
  });
  group('repositories on the member API', () {
    test('minecraft without dates or addresses from the server', () async {
      final repo = ServicesRepositoryImpl(
        ServicesRemoteDataSource(
          apiWith({
            '/v1/minecraft': {
              'online': true,
              'players_online': 3,
              'players_max': 20,
              'version': '26.2',
              'access_until': '2027-08-20',
              'addresses': [
                {'id': 'addr-0', 'label': 'Casa', 'masked_ip': ''},
              ],
            },
          }),
        ),
      );
      final s = (await repo.getMinecraftStatus()).tryGetSuccess()!;
      expect(s.online, isTrue);
      expect(s.myAllowedIps.single.label, 'Casa');
      expect(s.myAllowedIps.single.addedAt.year, 1970);
      expect((await repo.allowMyIp()).isError(), isTrue);
    });
  });
}
