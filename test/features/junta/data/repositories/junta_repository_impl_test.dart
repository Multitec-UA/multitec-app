import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/dtos/junta_dtos.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';

class MockJuntaDataSource extends Mock implements JuntaRemoteDataSource {}

void main() {
  late MockJuntaDataSource ds;
  late JuntaRepositoryImpl repo;

  setUp(() {
    ds = MockJuntaDataSource();
    repo = JuntaRepositoryImpl(ds);
  });

  test('maps summary, approvals and services', () async {
    when(ds.getSummary).thenAnswer(
      (_) async => const JuntaSummaryDto(membersCount: 9, seatsTotal: 150),
    );
    when(ds.getPendingApprovals).thenAnswer(
      (_) async => [const PendingApprovalDto(id: 'ap', firstName: 'Ana')],
    );
    when(ds.getServiceHealth).thenAnswer(
      (_) async => [const ServiceHealthDto(name: 'Minecraft', ok: true)],
    );
    expect((await repo.getSummary()).tryGetSuccess()!.membersCount, 9);
    expect((await repo.getPendingApprovals()).tryGetSuccess()!.single.id, 'ap');
    expect((await repo.getServiceHealth()).tryGetSuccess()!.single.ok, isTrue);
  });

  test('decide: success, or the refusal code', () async {
    when(() => ds.decide('ap', approve: true)).thenAnswer((_) async {});
    expect((await repo.decide('ap', approve: true)).isSuccess(), isTrue);
    when(
      () => ds.decide('ap', approve: false),
    ).thenThrow(const ApiRefusal('not_available'));
    final f = (await repo.decide('ap', approve: false)).tryGetError();
    expect(f, isA<AppFailure>());
    expect(f?.code, 'not_available');
  });
}
