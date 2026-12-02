import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/cancel_info_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

import '../../../../helpers/demo_subscriptions.dart';

class MockDataSource extends Mock implements SubscriptionsRemoteDataSource {}

class MockNetworkService extends Mock implements NetworkService {}

Response<dynamic> ok(Object? data, String path) => Response<dynamic>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(path: path),
);

void main() {
  final now = DateTime(2026, 11, 28, 9);

  group('on a mocked data source', () {
    late MockDataSource ds;
    late SubscriptionsRepositoryImpl repo;

    setUp(() {
      ds = MockDataSource();
      repo = SubscriptionsRepositoryImpl(ds, () => now);
    });

    test(
      'getProfile maps /v1/me and keeps only an https device photo',
      () async {
        when(ds.getMe).thenAnswer(
          (_) async => const MeDto(role: MemberRole.socio, firstName: 'Ana'),
        );
        repo = SubscriptionsRepositoryImpl(
          ds,
          () => now,
          devicePhoto: () => 'https://lh3.googleusercontent.com/a/x',
        );
        var p = (await repo.getProfile()).tryGetSuccess()!;
        expect(p.firstName, 'Ana');
        expect(p.photoUrl, 'https://lh3.googleusercontent.com/a/x');

        repo = SubscriptionsRepositoryImpl(
          ds,
          () => now,
          devicePhoto: () => 'http://evil.example/x.jpg',
        );
        p = (await repo.getProfile()).tryGetSuccess()!;
        expect(p.photoUrl, isNull);
      },
    );

    test('a member reads the membership, never the application', () async {
      when(ds.getMe).thenAnswer(
        (_) async =>
            MeDto(role: MemberRole.socio, memberUntil: DateTime(2026, 12, 10)),
      );
      when(
        ds.getMembership,
      ).thenAnswer((_) async => const MembershipDto(cancelAtPeriodEnd: true));
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.expiring);
      verifyNever(ds.getMembershipApplication);
    });

    test('a visitor reads the application, never the membership', () async {
      when(
        ds.getMe,
      ).thenAnswer((_) async => const MeDto(role: MemberRole.visitor));
      when(ds.getMembershipApplication).thenAnswer(
        (_) async => const MembershipApplicationDto(state: 'rejected'),
      );
      final m = (await repo.getMembership()).tryGetSuccess()!;
      expect(m.state, MembershipState.notMember);
      verifyNever(ds.getMembership);
    });

    test('quoteRenewal keeps the days left', () async {
      when(ds.getMe).thenAnswer(
        (_) async => MeDto(
          role: MemberRole.socio,
          memberUntil: DateTime.utc(2027, 5, 12),
        ),
      );
      when(ds.getMembership).thenAnswer((_) async => const MembershipDto());
      final q = (await repo.quoteRenewal()).tryGetSuccess()!;
      expect(q.daysKept, 165);
      expect(q.amountCents, 1200);
    });

    test('previewCancellation falls back to member_until, then now', () async {
      when(
        ds.getCancelInfo,
      ).thenAnswer((_) async => const CancelInfoDto(kept: ['events', 'nope']));
      when(ds.getMe).thenAnswer(
        (_) async =>
            MeDto(role: MemberRole.socio, memberUntil: DateTime(2027, 5, 12)),
      );
      var p = (await repo.previewCancellation()).tryGetSuccess()!;
      expect(p.accessUntil, DateTime(2027, 5, 12));
      expect(p.kept, [MembershipBenefit.events]);

      when(
        ds.getMe,
      ).thenAnswer((_) async => const MeDto(role: MemberRole.socio));
      p = (await repo.previewCancellation()).tryGetSuccess()!;
      expect(p.accessUntil, now);
    });

    test('cancel forwards the reason and returns the Stripe page', () async {
      when(() => ds.cancelMembership(reason: CancelReason.other)).thenAnswer(
        (_) async => const RedirectDto(
          action: 'redirect',
          url: 'https://billing.stripe.com/p/session/x',
        ),
      );
      final r = await repo.cancel(reason: CancelReason.other);
      expect(r.tryGetSuccess()?.host, 'billing.stripe.com');
    });

    test('a done answer means nothing left to do', () async {
      when(
        ds.resumeMembership,
      ).thenAnswer((_) async => const RedirectDto(action: 'done'));
      final r = await repo.resumeMembership();
      expect(r.isSuccess(), isTrue);
      expect(r.tryGetSuccess(), isNull);
    });

    test('a redirect to a non-https page is a format failure', () async {
      when(ds.joinClaudeWaitlist).thenAnswer(
        (_) async =>
            const RedirectDto(action: 'redirect', url: 'http://evil.example'),
      );
      final r = await repo.joinClaudeWaitlist();
      expect(r.tryGetError(), isA<GenericFailure>());
      expect(r.tryGetError()?.code, 'format_error');
    });

    test('a page without url is a format failure', () async {
      when(ds.openBillingPortal).thenAnswer((_) async => const PageUrlDto());
      final r = await repo.openBillingPortal();
      expect(r.tryGetError()?.code, 'format_error');
    });

    test('addClaudeAccount lands on the chosen tier', () async {
      when(() => ds.addClaudeAccount(ClaudeTier.premium)).thenAnswer(
        (_) async => const CheckoutDto(
          checkoutUrl: 'https://claude.multitecua.com/?lang=es',
        ),
      );
      final uri = (await repo.addClaudeAccount(
        ClaudeTier.premium,
      )).tryGetSuccess();
      expect(
        uri.toString(),
        'https://claude.multitecua.com/?lang=es&tier=premium',
      );
    });

    test('a server error keeps its status and code', () async {
      final options = RequestOptions(path: '/v1/membership/resume');
      when(ds.resumeMembership).thenThrow(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 409,
            data: {'code': 'resume_instead'},
          ),
        ),
      );
      final r = await repo.resumeMembership();
      expect(r.tryGetError()?.code, 'http_409:resume_instead');
    });

    test('a lost connection is a network failure', () async {
      when(ds.getClaudeAccounts).thenThrow(const SocketException('offline'));
      final r = await repo.getClaudeAccounts();
      expect(r.tryGetError(), isA<NetworkFailure>());
      expect(r.tryGetError()?.code, 'network_error');
    });
  });

  group('over HTTP', () {
    late MockNetworkService api;
    late SubscriptionsRepositoryImpl repo;

    setUp(() {
      api = MockNetworkService();
      repo = httpSubscriptionsRepository(api, () => now);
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
