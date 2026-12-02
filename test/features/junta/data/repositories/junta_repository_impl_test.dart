import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/dtos/junta_dtos.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';

import '../../../../helpers/mt_api_mock.dart';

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
    ).thenThrow(ApiRefusal('not_available'));
    final f = (await repo.decide('ap', approve: false)).tryGetError();
    expect(f, isA<AppFailure>());
    expect(f?.code, 'not_available');
  });
  group('repositories on the member API', () {
    test('junta, links and notifications', () async {
      final m = apiWith({
        '/v1/junta/summary': {
          'members_count': 268,
          'pending_approvals': 0,
          'renewals_due': 14,
          'seats_used': 127,
          'seats_total': 150,
        },
        '/v1/junta/approvals': {'approvals': <Object>[]},
        '/v1/junta/services': {
          'services': [
            {'name': 'Minecraft', 'ok': true},
          ],
        },
        '/v1/links': {
          'links': [
            {
              'id': 'discord',
              'title': 'Discord',
              'url': 'https://discord.gg/x',
              'category': 'community',
            },
          ],
        },
        '/v1/notifications': {
          'notifications': [
            {
              'id': 'a',
              'kind': 'charge',
              'title': 'Cuota',
              'detail': '',
              'at': '2026-11-01T00:00:00',
              'unread': true,
            },
          ],
        },
      });
      final junta = JuntaRepositoryImpl(JuntaRemoteDataSource(m));
      expect((await junta.getSummary()).tryGetSuccess()!.membersCount, 268);
      expect((await junta.getPendingApprovals()).tryGetSuccess(), isEmpty);
      expect((await junta.getServiceHealth()).tryGetSuccess()!.single.ok, true);

      final links = LinksRepositoryImpl(LinksRemoteDataSource(m));
      final l = (await links.getLinks()).tryGetSuccess()!;
      expect(l.single.category, QuickLinkCategory.community);
      expect(
        (await links.setFavourite(
          'discord',
          favourite: true,
        )).tryGetSuccess()!.favourite,
        isTrue,
      );

      final notes = NotificationsRepositoryImpl(
        NotificationsRemoteDataSource(m),
      );
      expect(
        (await notes.getNotifications()).tryGetSuccess()!.single.unread,
        isTrue,
      );
      await notes.markAllRead();
      expect(
        (await notes.getNotifications()).tryGetSuccess()!.single.unread,
        isFalse,
      );
    });
  });
}
