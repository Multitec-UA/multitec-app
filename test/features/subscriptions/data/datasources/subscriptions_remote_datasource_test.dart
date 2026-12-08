import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

class MockNetworkService extends Mock implements NetworkService {}

Response<dynamic> ok(Object? data, String path) => Response<dynamic>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(path: path),
);

DioException refused(String path, {String code = 'not_member'}) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 403,
      data: {'code': code},
    ),
  );
}

void main() {
  final now = DateTime(2026, 11, 28, 9);
  late MockNetworkService api;
  late SubscriptionsRemoteDataSource ds;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    api = MockNetworkService();
    ds = SubscriptionsRemoteDataSource(api, () => now);
  });

  void answerGet(String path, Object? data) => when(
    () => api.get<dynamic>(path),
  ).thenAnswer((_) async => ok(data, path));

  void refuseGet(String path, {String code = 'not_member'}) => when(
    () => api.get<dynamic>(path),
  ).thenAnswer((_) async => throw refused(path, code: code));

  void answerPost(String path, Object? data) => when(
    () => api.post<dynamic>(
      path,
      data: any<Object?>(named: 'data'),
      options: any<Options?>(named: 'options'),
    ),
  ).thenAnswer((_) async => ok(data, path));

  /// The body and the options of the one POST to [path].
  (Object?, Options) sentTo(String path) {
    final captured = verify(
      () => api.post<dynamic>(
        path,
        data: captureAny<Object?>(named: 'data'),
        options: captureAny<Options?>(named: 'options'),
      ),
    ).captured;
    return (captured[0], captured[1] as Options);
  }

  group('reads', () {
    test('/v1/me gives the member and switches the server features', () async {
      final features = ServerFeatures.none();
      ds = SubscriptionsRemoteDataSource(api, () => now, features: features);
      answerGet('/v1/me', {
        'role': 'junta',
        'number': 7,
        'features': {'portal': true},
      });
      final me = await ds.getMe();
      expect(me.role, MemberRole.junta);
      expect(me.number, 7);
      expect(features.allows(ServerFeature.portal), isTrue);
      expect(features.allows(ServerFeature.cancel), isFalse);
    });

    test('/v1/me not_member is a visitor and switches nothing on', () async {
      final features = ServerFeatures.none();
      ds = SubscriptionsRemoteDataSource(api, () => now, features: features);
      refuseGet('/v1/me');
      final me = await ds.getMe();
      expect(me.role, MemberRole.visitor);
      expect(me.emailDomain, 'multitecua.com');
      expect(ServerFeature.values.where(features.allows), isEmpty);
    });

    test('any other 403 is rethrown', () async {
      refuseGet('/v1/me', code: 'forbidden');
      await expectLater(ds.getMe(), throwsA(isA<DioException>()));
    });

    test('/v1/membership is read as a membership', () async {
      answerGet('/v1/membership', {'cancel_at_period_end': true});
      expect((await ds.getMembership()).cancelAtPeriodEnd, isTrue);
    });

    test('every read carries the options given for reads', () async {
      final fresh = Options(extra: {'fresh': true});
      ds = SubscriptionsRemoteDataSource(api, () => now, readOptions: fresh);
      when(() => api.get<dynamic>('/v1/me', options: fresh)).thenAnswer(
        (_) async =>
            ok({'role': 'socio', 'member_until': '2026-12-10'}, '/v1/me'),
      );
      when(() => api.get<dynamic>('/v1/membership', options: fresh)).thenAnswer(
        (_) async => ok({'cancel_at_period_end': true}, '/v1/membership'),
      );

      await ds.getMe();
      expect((await ds.getMembership()).cancelAtPeriodEnd, isTrue);

      verify(() => api.get<dynamic>('/v1/me', options: fresh)).called(1);
      verify(
        () => api.get<dynamic>('/v1/membership', options: fresh),
      ).called(1);
    });

    test('a non-object answer is a format error', () async {
      answerGet('/v1/membership', <Object>[]);
      await expectLater(ds.getMembership(), throwsFormatException);
    });

    test('/v1/membership/application gives its state', () async {
      answerGet('/v1/membership/application', {'state': 'rejected'});
      expect((await ds.getMembershipApplication()).state, 'rejected');
    });

    test('application not_member means no application', () async {
      refuseGet('/v1/membership/application');
      expect((await ds.getMembershipApplication()).state, isNull);
    });

    test('/v1/membership/cancel-info is read', () async {
      answerGet('/v1/membership/cancel-info', {
        'access_until': '2027-05-12',
        'kept': ['events'],
      });
      final info = await ds.getCancelInfo();
      expect(info.accessUntil, DateTime(2027, 5, 12));
      expect(info.kept, ['events']);
    });

    test('/v1/claude/seats is read', () async {
      answerGet('/v1/claude/seats', {'can_add': true});
      expect((await ds.getClaudeAccounts()).canAdd, isTrue);
    });

    test('/v1/claude/seats not_member: none, blocked', () async {
      refuseGet('/v1/claude/seats');
      final c = (await ds.getClaudeAccounts()).toDomain();
      expect(c.accounts, isEmpty);
      expect(c.canAdd, isFalse);
      expect(c.addBlocked, ClaudeAddBlocked.notMember);
    });
  });

  group('writes', () {
    final key = '${now.microsecondsSinceEpoch}';

    final writes =
        <String, Future<Object?> Function(SubscriptionsRemoteDataSource)>{
          '/v1/membership/renew': (d) => d.startRenewal(),
          '/v1/membership/portal': (d) => d.openBillingPortal(),
          '/v1/membership/join': (d) => d.join(),
          '/v1/membership/resume': (d) => d.resumeMembership(),
          '/v1/claude/waitlist': (d) => d.joinClaudeWaitlist(),
          '/v1/claude/seats/sub_A1/cancel': (d) =>
              d.cancelClaudeAccount('sub_A1'),
          '/v1/claude/seats/sub_A1/resume': (d) =>
              d.resumeClaudeAccount('sub_A1'),
          '/v1/claude/seats/sub_A1/portal': (d) =>
              d.claudeAccountPortal('sub_A1'),
        };

    for (final MapEntry(key: path, value: call) in writes.entries) {
      test(
        '$path posts an empty JSON object with an idempotency key',
        () async {
          answerPost(path, {'url': 'https://pay.example.invalid/x'});
          await call(ds);
          final (body, options) = sentTo(path);
          expect(body, isA<Map<String, dynamic>>());
          expect(body, isEmpty);
          expect(options.headers, {'Idempotency-Key': key});
        },
      );
    }

    test('cancel sends the reason key, or nothing', () async {
      answerPost('/v1/membership/cancel', <String, dynamic>{});
      await ds.cancelMembership(reason: CancelReason.notUsing);
      expect(sentTo('/v1/membership/cancel').$1, {'reason': 'not_using'});
      await ds.cancelMembership();
      expect(sentTo('/v1/membership/cancel').$1, isEmpty);
    });

    test('cancel returns the redirect answer', () async {
      answerPost('/v1/membership/cancel', {
        'action': 'redirect',
        'url': 'https://billing.stripe.com/p/session/x',
      });
      final r = await ds.cancelMembership();
      expect(r.toDomain()?.host, 'billing.stripe.com');
    });

    test('a page answer that is not an object is a format error', () async {
      answerPost('/v1/membership/renew', 'nope');
      await expectLater(ds.startRenewal(), throwsFormatException);
    });

    test('addClaudeAccount posts the tier and reads checkout_url', () async {
      answerPost('/v1/claude/seats', {
        'checkout_url': 'https://checkout.stripe.com/c/pay/cs_x',
      });
      final dto = await ds.addClaudeAccount(ClaudeTier.premium);
      final (body, options) = sentTo('/v1/claude/seats');
      expect(body, {'tier': 'premium'});
      expect(options.headers, {'Idempotency-Key': key});
      expect(dto.checkoutUrl, 'https://checkout.stripe.com/c/pay/cs_x');
    });

    test('a bad account id never reaches the network', () async {
      for (final id in ['sub_../x', '../me', 'sub_A1/../../junta', '']) {
        await expectLater(
          ds.cancelClaudeAccount(id),
          throwsFormatException,
          reason: id,
        );
      }
      verifyNever(
        () => api.post<dynamic>(
          any(),
          data: any<Object?>(named: 'data'),
          options: any<Options?>(named: 'options'),
        ),
      );
    });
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
    expect(SubscriptionsRemoteDataSource.isNotMember(StateError('x')), isFalse);
  });
}
