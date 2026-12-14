import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart' show Result;
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_mapper.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/cancel_info_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

import '../../../../helpers/not_member_api.dart';
import '../../../../helpers/pump_mt.dart';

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

  group('one /v1/me for concurrent readers', () {
    late MockDataSource ds;
    late SubscriptionsRepositoryImpl repo;

    setUp(() {
      ds = MockDataSource();
      repo = SubscriptionsRepositoryImpl(ds, () => now);
      when(ds.getMembership).thenAnswer((_) async => const MembershipDto());
    });

    test('the profile and the membership loaded together share one '
        'request', () async {
      final me = Completer<MeDto>();
      when(ds.getMe).thenAnswer((_) => me.future);

      final profile = repo.getProfile();
      final membership = repo.getMembership();
      me.complete(const MeDto(role: MemberRole.socio, firstName: 'Ana'));

      expect((await profile).tryGetSuccess()?.firstName, 'Ana');
      expect((await membership).isSuccess(), isTrue);
      verify(ds.getMe).called(1);
    });

    test('a later read asks again: nothing is kept after it ends', () async {
      when(
        ds.getMe,
      ).thenAnswer((_) async => const MeDto(role: MemberRole.socio));

      await repo.getProfile();
      await repo.getProfile();

      verify(ds.getMe).called(2);
    });

    test('a failure reaches every waiting reader, and the next read asks '
        'again', () async {
      final me = Completer<MeDto>();
      when(ds.getMe).thenAnswer((_) => me.future);

      final profile = repo.getProfile();
      final membership = repo.getMembership();
      me.completeError(const SocketException('offline'));

      expect((await profile).tryGetError(), isA<NetworkFailure>());
      expect((await membership).tryGetError(), isA<NetworkFailure>());
      verify(ds.getMe).called(1);

      when(
        ds.getMe,
      ).thenAnswer((_) async => const MeDto(role: MemberRole.socio));
      expect((await repo.getProfile()).isSuccess(), isTrue);
      verify(ds.getMe).called(1);
    });
  });

  // The data source lets the api host's `403 not_member` through; the
  // repository turns it into the visitor answers.
  group('not_member from the data source', () {
    late MockDataSource ds;
    late SubscriptionsRepositoryImpl repo;

    setUp(() {
      ds = MockDataSource();
      repo = SubscriptionsRepositoryImpl(ds, () => now);
    });

    test('getMe: the profile is a visitor of multitecua.com', () async {
      when(ds.getMe).thenAnswer((_) async => throw refused('/v1/me'));
      final p = (await repo.getProfile()).tryGetSuccess();
      expect(p, isNotNull);
      expect(p!.role, MemberRole.visitor);
    });

    test('getMe: a visitor reads the application, refused too: no '
        'application', () async {
      when(ds.getMe).thenAnswer((_) async => throw refused('/v1/me'));
      when(
        ds.getMembershipApplication,
      ).thenAnswer((_) async => throw refused('/v1/membership/application'));
      final m = (await repo.getMembership()).tryGetSuccess();
      expect(m, isNotNull);
      expect(m!.state, MembershipState.notMember);
      expect(m.application, isNull);
      verifyNever(ds.getMembership);
    });

    test('getClaudeAccounts: none, blocked because not a member', () async {
      when(
        ds.getClaudeAccounts,
      ).thenAnswer((_) async => throw refused('/v1/claude/seats'));
      final c = (await repo.getClaudeAccounts()).tryGetSuccess();
      expect(c, isNotNull);
      expect(c!.accounts, isEmpty);
      expect(c.canAdd, isFalse);
      expect(c.addBlocked, ClaudeAddBlocked.notMember);
    });

    test('a shared /v1/me refused with not_member is a visitor for every '
        'waiting reader', () async {
      final me = Completer<MeDto>();
      when(ds.getMe).thenAnswer((_) => me.future);
      when(
        ds.getMembershipApplication,
      ).thenAnswer((_) async => const MembershipApplicationDto());

      final profile = repo.getProfile();
      final membership = repo.getMembership();
      me.completeError(refused('/v1/me'));

      expect((await profile).tryGetSuccess()?.role, MemberRole.visitor);
      expect(
        (await membership).tryGetSuccess()?.state,
        MembershipState.notMember,
      );
      verify(ds.getMe).called(1);
    });

    test('any other 403 is the same failure as before', () async {
      final forbidden = refused('/v1/me', code: 'forbidden');
      final expected = const FailureMapper().map(forbidden);
      when(ds.getMe).thenAnswer((_) async => throw forbidden);
      when(ds.getClaudeAccounts).thenAnswer((_) async => throw forbidden);
      when(
        ds.getMembershipApplication,
      ).thenAnswer((_) async => throw forbidden);

      for (final r in [
        await repo.getProfile(),
        await repo.getMembership(),
        await repo.getClaudeAccounts(),
      ]) {
        expect(r.tryGetError().runtimeType, expected.runtimeType);
        expect(r.tryGetError()?.code, expected.code);
      }
    });

    test('a visitor whose application read fails with another error keeps '
        'that failure', () async {
      when(
        ds.getMe,
      ).thenAnswer((_) async => const MeDto(role: MemberRole.visitor));
      when(
        ds.getMembershipApplication,
      ).thenAnswer((_) async => throw const SocketException('offline'));
      final r = await repo.getMembership();
      expect(r.tryGetError(), isA<NetworkFailure>());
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

  group('per-account actions over HTTP', () {
    late MockNetworkService api;
    late SubscriptionsRepositoryImpl repo;
    setUp(() {
      api = MockNetworkService();
      repo = httpSubscriptionsRepository(api, testClock);
    });

    test('cancel goes to that account only', () async {
      when(
        () => api.post<dynamic>(
          '/v1/claude/seats/sub_B2/cancel',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          data: {'action': 'done', 'access_until': '2026-12-25'},
          statusCode: 200,
          requestOptions: RequestOptions(),
        ),
      );
      final r = await repo.cancelClaudeAccount('sub_B2');
      expect(r.isSuccess(), isTrue);
    });

    test('a bad id never reaches the network', () async {
      for (final id in ['sub_../x', '../me', 'sub_A1/../../junta', '']) {
        final r = await repo.cancelClaudeAccount(id);
        expect(r.isError(), isTrue, reason: id);
      }
      verifyNever(
        () => api.post<dynamic>(
          any(),
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      );
    });

    test('checkout must be https', () async {
      when(
        () => api.post<dynamic>(
          '/v1/claude/seats',
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          data: {'checkout_url': 'javascript:alert(1)'},
          statusCode: 200,
          requestOptions: RequestOptions(),
        ),
      );
      final r = await repo.addClaudeAccount(ClaudeTier.standard);
      expect(r.isError(), isTrue);
    });
  });
  group('an account in no member feed', () {
    test('the profile is a visitor, and no action is switched on', () async {
      final features = ServerFeatures.none();
      final repo = httpSubscriptionsRepository(
        notMemberApi(),
        testClock,
        features: features,
      );
      final profile = (await repo.getProfile()).tryGetSuccess();
      expect(profile, isNotNull);
      expect(profile!.role, MemberRole.visitor);
      expect(ServerFeature.values.where(features.allows), isEmpty);
    });

    test('the fee is "not a member", with no application', () async {
      final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
      final m = (await repo.getMembership()).tryGetSuccess();
      expect(m, isNotNull);
      expect(m!.state, MembershipState.notMember);
      expect(m.application, isNull);
    });

    test('Claude: no accounts, blocked because not a member', () async {
      final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
      final c = (await repo.getClaudeAccounts()).tryGetSuccess();
      expect(c, isNotNull);
      expect(c!.accounts, isEmpty);
      expect(c.canAdd, isFalse);
      expect(c.addBlocked, ClaudeAddBlocked.notMember);
    });

    test('any other 403 is still an error', () async {
      final repo = httpSubscriptionsRepository(
        notMemberApi(code: 'forbidden'),
        testClock,
      );
      expect((await repo.getProfile()).isError(), isTrue);
      expect((await repo.getMembership()).isError(), isTrue);
      expect((await repo.getClaudeAccounts()).isError(), isTrue);
    });

    test('isNotMember wants the status AND the code', () {
      expect(
        SubscriptionsRemoteDataSource.isNotMember(refused('/v1/me')),
        isTrue,
      );
      expect(
        SubscriptionsRemoteDataSource.isNotMember(
          refused('/v1/me', code: 'forbidden'),
        ),
        isFalse,
      );
      final options = RequestOptions(path: '/v1/me');
      final notFound = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 404,
          data: {'code': 'not_member'},
        ),
      );
      expect(SubscriptionsRemoteDataSource.isNotMember(notFound), isFalse);
      expect(
        SubscriptionsRemoteDataSource.isNotMember(StateError('x')),
        isFalse,
      );
    });
  });

  // Every error but `403 not_member` keeps its own failure, on every read,
  // whether one reader asks or several share the same /v1/me.
  group('errors other than not_member over HTTP', () {
    DioException badResponse(String path, int status, Object? body) {
      final options = RequestOptions(path: path);
      return DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: status,
          data: body,
        ),
      );
    }

    final errors = <String, Object Function(String path)>{
      '403 without a body': (p) => badResponse(p, 403, null),
      '401 with the not_member code': (p) =>
          badResponse(p, 401, {'code': 'not_member'}),
      '500': (p) => badResponse(p, 500, {'code': 'boom'}),
      'a lost connection': (p) => DioException(
        requestOptions: RequestOptions(path: p),
        type: DioExceptionType.connectionError,
      ),
      'a timeout': (p) => DioException(
        requestOptions: RequestOptions(path: p),
        type: DioExceptionType.receiveTimeout,
      ),
      'a bug': (p) => StateError('bad state on $p'),
    };

    Matcher sameFailureAs(Object error) {
      final expected = const FailureMapper().map(error);
      return isA<Failure>()
          .having((f) => f.runtimeType, 'type', expected.runtimeType)
          .having((f) => f.code, 'code', expected.code);
    }

    for (final MapEntry(key: kind, value: error) in errors.entries) {
      test('$kind fails every read with its own failure and switches no '
          'feature on', () async {
        final api = MockNetworkService();
        when(() => api.get<dynamic>(any())).thenAnswer(
          (i) async => Error.throwWithStackTrace(
            error(i.positionalArguments[0] as String),
            StackTrace.current,
          ),
        );
        final features = ServerFeatures.none();
        final repo = httpSubscriptionsRepository(
          api,
          () => now,
          features: features,
        );

        final reads = <String, Future<Result<Object?, Failure>> Function()>{
          'getProfile': repo.getProfile,
          'getMembership': repo.getMembership,
          'quoteRenewal': repo.quoteRenewal,
          'getClaudeAccounts': repo.getClaudeAccounts,
          'previewCancellation': repo.previewCancellation,
        };
        for (final MapEntry(key: name, value: read) in reads.entries) {
          expect(
            (await read()).tryGetError(),
            sameFailureAs(error('/v1/me')),
            reason: name,
          );
        }
        expect(ServerFeature.values.where(features.allows), isEmpty);
      });

      test('$kind reaches every reader waiting on one /v1/me, and a later '
          'read asks again', () async {
        final api = MockNetworkService();
        final gate = Completer<void>();
        when(() => api.get<dynamic>(any())).thenAnswer((i) async {
          await gate.future;
          Error.throwWithStackTrace(
            error(i.positionalArguments[0] as String),
            StackTrace.current,
          );
        });
        final repo = httpSubscriptionsRepository(api, () => now);

        final waiting = [
          repo.getProfile(),
          repo.getProfile(),
          repo.getMembership(),
        ];
        gate.complete();
        for (final r in await Future.wait(waiting)) {
          expect(r.tryGetError(), sameFailureAs(error('/v1/me')));
        }
        verify(() => api.get<dynamic>('/v1/me')).called(1);

        when(
          () => api.get<dynamic>('/v1/me'),
        ).thenAnswer((_) async => ok({'role': 'socio'}, '/v1/me'));
        expect((await repo.getProfile()).isSuccess(), isTrue);
        verify(() => api.get<dynamic>('/v1/me')).called(1);
      });
    }

    test("not_member: the renewal quote is the visitor's, the cancellation "
        'preview stays an error', () async {
      final repo = httpSubscriptionsRepository(notMemberApi(), () => now);
      expect((await repo.quoteRenewal()).isSuccess(), isTrue);
      expect(
        (await repo.previewCancellation()).tryGetError(),
        sameFailureAs(refused('/v1/membership/cancel-info')),
      );
    });

    test('the server features change only on a /v1/me that answers; a later '
        'not_member keeps them', () async {
      final api = MockNetworkService();
      final features = ServerFeatures.none();
      final repo = httpSubscriptionsRepository(
        api,
        () => now,
        features: features,
      );
      when(() => api.get<dynamic>('/v1/me')).thenAnswer(
        (_) async => ok({
          'role': 'socio',
          'features': {'cancel': true},
        }, '/v1/me'),
      );
      await repo.getProfile();
      expect(ServerFeature.values.where(features.allows), [
        ServerFeature.cancel,
      ]);

      when(
        () => api.get<dynamic>('/v1/me'),
      ).thenAnswer((_) async => throw refused('/v1/me'));
      expect(
        (await repo.getProfile()).tryGetSuccess()?.role,
        MemberRole.visitor,
      );
      expect(ServerFeature.values.where(features.allows), [
        ServerFeature.cancel,
      ]);
    });
  });

  // R2-security 1, app side: every write is JSON and none uses the id-less
  // seat routes, so the server can refuse form posts and drop those routes.
  group('writes', () {
    test('a write without fields still sends a JSON object', () async {
      final api = MockNetworkService();
      Object? sent;
      when(
        () => api.post<dynamic>(
          any(),
          data: any<dynamic>(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        sent = inv.namedArguments[#data];
        return Response<dynamic>(
          data: <String, dynamic>{},
          statusCode: 200,
          requestOptions: RequestOptions(path: '/v1/membership/resume'),
        );
      });
      final repo = httpSubscriptionsRepository(api, testClock);
      await repo.resumeMembership();
      expect(sent, isA<Map<String, dynamic>>());
    });

    test('nothing in lib/ calls an id-less /claude/seat/ route', () {
      final hits = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (f.readAsStringSync().contains("'/v1/claude/seat/")) {
          hits.add(f.path);
        }
      }
      expect(hits, isEmpty);
    });
  });
}
