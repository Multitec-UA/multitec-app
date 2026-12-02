import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  group('JuntaRemoteDataSource', () {
    test('reads /v1/junta/summary, approvals and services', () async {
      final api = apiWith({
        '/v1/junta/summary': {'members_count': 268},
        '/v1/junta/approvals': {
          'approvals': [
            {'id': 'ap', 'first_name': 'Ana'},
          ],
        },
        '/v1/junta/services': {
          'services': [
            {'name': 'Minecraft', 'ok': true},
          ],
        },
      });
      final ds = JuntaRemoteDataSource(api);
      expect((await ds.getSummary()).membersCount, 268);
      expect((await ds.getPendingApprovals()).single.firstName, 'Ana');
      expect((await ds.getServiceHealth()).single.name, 'Minecraft');
      verify(() => api.get<dynamic>('/v1/junta/summary')).called(1);
      verify(() => api.get<dynamic>('/v1/junta/approvals')).called(1);
      verify(() => api.get<dynamic>('/v1/junta/services')).called(1);
    });

    test('deciding is refused without calling the server', () async {
      final api = MockNetworkService();
      await expectLater(
        JuntaRemoteDataSource(api).decide('ap', approve: true),
        throwsA(
          isA<ApiRefusal>().having((r) => r.code, 'code', 'not_available'),
        ),
      );
      verifyZeroInteractions(api);
    });
  });

  test('mock: a decision leaves the list and the count', () async {
    final ds = JuntaMockDataSource();
    expect((await ds.getSummary()).pendingApprovals, 3);
    await ds.decide('ap-1', approve: true);
    expect((await ds.getPendingApprovals()).map((a) => a.id), ['ap-2', 'ap-3']);
    expect((await ds.getSummary()).pendingApprovals, 2);
    expect((await ds.getServiceHealth()).length, 3);
  });
}
