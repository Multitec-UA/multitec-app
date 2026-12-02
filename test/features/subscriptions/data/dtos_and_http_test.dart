import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/http_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

class MockNetworkService extends Mock implements NetworkService {}

Response<dynamic> ok(Object? data, String path) => Response<dynamic>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(path: path),
);

void main() {
  final now = DateTime(2026, 11, 28, 9);

  group('MeDto', () {
    test('maps a member', () {
      final me = MeDto.fromJson({
        'number': 1042,
        'first_name': 'Lucía',
        'member_until': '2027-05-12',
        'days_left': 165,
        'account_active': true,
        'role': 'junta',
        'email': 'lucia@multitecua.com',
      });
      expect(me.role, MemberRole.junta);
      expect(me.number, 1042);
      expect(me.memberUntil, DateTime(2027, 5, 12));
      final profile = me.toDomain();
      expect(profile.emailDomain, 'multitecua.com');
      expect(profile.firstName, 'Lucía');
    });

    test('a visitor is recognised by state or role', () {
      expect(MeDto.fromJson({'state': 'visitor'}).role, MemberRole.visitor);
      expect(MeDto.fromJson({'role': 'visitor'}).role, MemberRole.visitor);
    });

    test('unknown roles become socio and missing fields do not crash', () {
      final me = MeDto.fromJson({'role': 'wizard'});
      expect(me.role, MemberRole.socio);
      expect(me.toDomain().firstName, '');
    });
  });

  group('MembershipDto', () {
    final me = MeDto.fromJson({'role': 'socio', 'member_until': '2027-05-12'});

    test('maps invoices and derives an active state', () {
      final dto = MembershipDto.fromJson({
        'next_charge': '2027-05-12',
        'cancel_at_period_end': false,
        'amount_cents': 1200,
        'invoices': [
          {
            'id': 'in_1',
            'issued_at': '2026-05-12',
            'amount_cents': 1200,
            'pdf_url': 'https://example.invalid/in_1.pdf',
          },
        ],
      });
      final m = dto.toDomain(me: me, now: now);
      expect(m.state, MembershipState.active);
      expect(m.autoRenew, isTrue);
      expect(m.nextChargeAt, DateTime(2027, 5, 12));
      expect(m.invoices.single.pdfUrl, isNotNull);
      expect(m.lastPayment?.id, 'in_1');
    });

    test('cancel_at_period_end means no automatic renewal', () {
      final m = MembershipDto.fromJson({
        'cancel_at_period_end': true,
        'next_charge': '2027-05-12',
      }).toDomain(me: me, now: now);
      expect(m.state, MembershipState.noAutoRenew);
      expect(m.nextChargeAt, isNull);
    });

    test('application paid_pending_approval wins', () {
      final visitorMe = MeDto.fromJson({'role': 'socio'});
      final m = MembershipDto.fromJson({
        'application': 'paid_pending_approval',
      }).toDomain(me: visitorMe, now: now);
      expect(m.state, MembershipState.pendingApproval);
    });
  });

  group('ClaudeSeatDto', () {});

  group('HttpSubscriptionsRepository', () {
    late MockNetworkService api;
    late HttpSubscriptionsRepository repo;

    setUp(() {
      api = MockNetworkService();
      repo = HttpSubscriptionsRepository(api, () => now);
    });

    test('getMembership joins /v1/me and /v1/membership', () async {
      when(() => api.get<dynamic>('/v1/me')).thenAnswer(
        (_) async =>
            ok({'role': 'socio', 'member_until': '2026-12-10'}, '/v1/me'),
      );
      when(() => api.get<dynamic>('/v1/membership')).thenAnswer(
        (_) async => ok({'cancel_at_period_end': true}, '/v1/membership'),
      );
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.expiring);
    });

    test('every read carries the options given for reads', () async {
      final fresh = Options(extra: {'fresh': true});
      repo = HttpSubscriptionsRepository(api, () => now, readOptions: fresh);
      when(() => api.get<dynamic>('/v1/me', options: fresh)).thenAnswer(
        (_) async =>
            ok({'role': 'socio', 'member_until': '2026-12-10'}, '/v1/me'),
      );
      when(() => api.get<dynamic>('/v1/membership', options: fresh)).thenAnswer(
        (_) async => ok({'cancel_at_period_end': true}, '/v1/membership'),
      );

      final m = (await repo.getMembership()).tryGetSuccess()!;

      expect(m.state, MembershipState.expiring);
      verify(() => api.get<dynamic>('/v1/me', options: fresh)).called(1);
      verify(
        () => api.get<dynamic>('/v1/membership', options: fresh),
      ).called(1);
    });

    test('a visitor reads the application endpoint instead', () async {
      when(
        () => api.get<dynamic>('/v1/me'),
      ).thenAnswer((_) async => ok({'state': 'visitor'}, '/v1/me'));
      when(
        () => api.get<dynamic>('/v1/membership/application'),
      ).thenAnswer((_) async => ok({'state': 'paid_pending_approval'}, '/a'));
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.pendingApproval);
    });

    test('startRenewal posts and returns the url', () async {
      when(
        () => api.post<dynamic>(
          '/v1/membership/renew',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => ok({'url': 'https://pay.example.invalid/x'}, '/r'),
      );
      final url = (await repo.startRenewal()).tryGetSuccess();
      expect(url, Uri.parse('https://pay.example.invalid/x'));
    });

    test('a response without url is a failure, not a crash', () async {
      when(
        () => api.post<dynamic>(
          '/v1/membership/portal',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer((_) async => ok(<String, dynamic>{}, '/p'));
      final result = await repo.openBillingPortal();
      expect(result.tryGetError(), isA<GenericFailure>());
    });
  });
}
