import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/network/interceptors/auth_interceptor.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/user/data/dtos/user_dto.dart';

/// Firebase stand-in: hands out `tok-<n>`; a forced refresh moves to the
/// next number. `null` while signed out.
class FakeTokens implements FirebaseAuthDataSource {
  int version = 1;
  bool signedIn = true;
  bool failNext = false;
  final calls = <bool>[];

  @override
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async {
    calls.add(forceRefresh);
    if (failNext) {
      failNext = false;
      throw Exception('network');
    }
    if (!signedIn) return null;
    if (forceRefresh) version++;
    return 'tok-$version';
  }

  @override
  Future<void> signInWithGoogle() async {}
  @override
  Future<void> signOut() async {}
  @override
  UserDTO? getCurrentUser() => null;
  @override
  Stream<firebase_auth.User?> authStateChanges() => const Stream.empty();
  @override
  Stream<String?> idTokenChanges() => const Stream.empty();
}

/// The API: 200 only for the tokens in [accepted], 401 otherwise.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.accepted);
  final Set<String> accepted;
  final seen = <String?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final auth = options.headers['Authorization'] as String?;
    seen.add(auth);
    final ok = auth != null && accepted.contains(auth.substring(7));
    return ResponseBody.fromString(
      jsonEncode(ok ? {'ok': true} : {'code': 'unauthenticated'}),
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeTokens tokens;
  late AuthService auth;

  Dio client(FakeApi api) {
    final retry = Dio()..httpClientAdapter = api;
    return Dio(BaseOptions(baseUrl: 'https://api.example.test/api'))
      ..httpClientAdapter = api
      ..interceptors.add(AuthInterceptor(auth.freshToken, retryClient: retry));
  }

  setUp(() {
    tokens = FakeTokens();
    auth = AuthService(tokens);
  });

  test('asks for a token on every request and sends it as Bearer', () async {
    final api = FakeApi({'tok-1'});
    final dio = client(api);
    await dio.get<dynamic>('/v1/me');
    await dio.get<dynamic>('/v1/me');
    expect(api.seen, ['Bearer tok-1', 'Bearer tok-1']);
    expect(tokens.calls, [false, false]);
  });

  test('a 401 is retried once with a forced refresh', () async {
    final api = FakeApi({'tok-2'});
    final r = await client(api).get<dynamic>('/v1/me');
    expect(r.statusCode, 200);
    expect(api.seen, ['Bearer tok-1', 'Bearer tok-2']);
    expect(tokens.calls, [false, true]);
  });

  test('a second 401 reaches the caller, no third try', () async {
    final api = FakeApi({});
    await expectLater(
      client(api).get<dynamic>('/v1/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(api.seen, hasLength(2));
  });

  test('signed out: no header, and the 401 is not retried', () async {
    tokens.signedIn = false;
    final api = FakeApi({'tok-1'});
    await expectLater(
      client(api).get<dynamic>('/v1/me'),
      throwsA(isA<DioException>()),
    );
    expect(api.seen, [null]);
  });

  test('a failed refresh falls back to the last token seen', () async {
    final api = FakeApi({'tok-1'});
    final dio = client(api);
    await dio.get<dynamic>('/v1/me');
    tokens.failNext = true;
    await dio.get<dynamic>('/v1/me');
    expect(api.seen, ['Bearer tok-1', 'Bearer tok-1']);
  });

  group('a retry that fails', () {
    /// The interceptor, then one placed after it, as the cache is.
    ({Dio dio, List<DioException> later}) clientWithRetry(
      HttpClientAdapter retryApi,
    ) {
      final later = <DioException>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api'))
        ..httpClientAdapter = FakeApi({})
        ..interceptors.add(
          AuthInterceptor(
            auth.freshToken,
            retryClient: Dio()..httpClientAdapter = retryApi,
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onError: (e, handler) {
              later.add(e);
              handler.next(e);
            },
          ),
        );
      return (dio: dio, later: later);
    }

    test('without an answer reaches the caller as that failure', () async {
      final c = clientWithRetry(_Offline());

      await expectLater(
        c.dio.get<dynamic>('/v1/me'),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.connectionError)
              .having((e) => e.response, 'response', isNull),
        ),
      );
    });

    for (final status in [403, 404, 422, 503]) {
      test('with a $status reaches the caller as that $status', () async {
        final c = clientWithRetry(_Answers(status));

        await expectLater(
          c.dio.get<dynamic>('/v1/me'),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'status',
              status,
            ),
          ),
        );
      });
    }

    for (final retryApi in [_Offline(), _Answers(503), _Answers(403)]) {
      test('is marked so no kept answer replaces it ($retryApi)', () async {
        final c = clientWithRetry(retryApi);

        await expectLater(
          c.dio.get<dynamic>('/v1/me'),
          throwsA(isA<DioException>()),
        );

        expect(
          c.later.single.requestOptions.extra[CacheService.noFallbackKey],
          isTrue,
        );
      });
    }

    test('an ordinary failure is not marked', () async {
      tokens.signedIn = false;
      final c = clientWithRetry(_Offline());

      await expectLater(
        c.dio.get<dynamic>('/v1/me'),
        throwsA(isA<DioException>()),
      );

      expect(
        c.later.single.requestOptions.extra[CacheService.noFallbackKey],
        isNull,
      );
    });
  });
}

class _Offline implements HttpClientAdapter {
  @override
  String toString() => 'no answer';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => throw DioException.connectionError(
    requestOptions: options,
    reason: 'offline',
  );

  @override
  void close({bool force = false}) {}
}

class _Answers implements HttpClientAdapter {
  _Answers(this.status);
  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'code': 'no'}),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}

  @override
  String toString() => 'a $status';
}
