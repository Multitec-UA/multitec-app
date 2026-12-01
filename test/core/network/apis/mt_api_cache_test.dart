import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_cache.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// Answers each request with the next queued step: a status code with a body
/// (always `no-store`, as the member API does), or a connection failure.
class _ScriptedApi implements HttpClientAdapter {
  final List<Object> steps = [];
  final seen = <Uri>[];

  void answer(int status, String body) => steps.add((status, body));
  void failConnection() => steps.add(#offline);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options.uri);
    final step = steps.removeAt(0);
    if (step case (final int status, final String body)) {
      return ResponseBody.fromBytes(
        utf8.encode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.textPlainContentType],
          'cache-control': ['no-store'],
        },
      );
    }
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The real service on the in-memory store, so no test touches a file.
class _InMemoryService extends DioCacheInterceptorService {
  _InMemoryService({super.keyScope});

  @override
  Future<HttpCache> buildCache({required CacheOptions options}) =>
      super.buildCache(
        options: CacheOptions(
          storeType: CacheStoreType.memory,
          policy: options.policy,
          hitCacheOnErrorCodes: options.hitCacheOnErrorCodes,
          hitCacheOnNetworkFailure: options.hitCacheOnNetworkFailure,
          maxStale: options.maxStale,
        ),
      );
}

void main() {
  late MtApiCache cache;
  late _ScriptedApi api;
  late AppLocaleProvider locale;
  late MtApiClient client;
  String? member;

  setUp(() async {
    member = 'ana';
    cache = await MtApiCache.create(
      service: _InMemoryService(keyScope: () => member),
    );
    api = _ScriptedApi();
    locale = AppLocaleProvider();
    client = MtApiClient(
      tokenProvider: ({forceRefresh = false}) async => 'tok',
      localeProvider: locale,
      cache: cache.interceptor,
      baseUrl: 'https://example.test',
      httpClientAdapter: api,
    );
  });

  Future<Response<String>> me() => client.get<String>('/v1/me');

  Matcher failsWithStatus(int status) => throwsA(
    isA<DioException>().having((e) => e.response?.statusCode, 'status', status),
  );

  group('every GET, although the server says no-store', () {
    test('gets the fresh answer while the network works', () async {
      api
        ..answer(200, 'first')
        ..answer(200, 'second');

      await me();

      expect((await me()).data, 'second');
      expect(api.seen, hasLength(2));
    });

    test('gets the last good answer on a connection failure', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await me();

      expect((await me()).data, 'first');
    });

    for (final status in [500, 502, 503, 504]) {
      test('gets the last good answer on a $status', () async {
        api
          ..answer(200, 'first')
          ..answer(status, 'down');

        await me();

        expect((await me()).data, 'first');
      });
    }

    for (final status in [403, 404]) {
      test('never hides a $status behind the kept answer', () async {
        api
          ..answer(200, 'first')
          ..answer(status, 'no');

        await me();

        await expectLater(me(), failsWithStatus(status));
      });
    }

    test('fails as before when nothing was kept yet', () async {
      api.failConnection();

      await expectLater(me(), throwsA(isA<DioException>()));
    });

    test('keeps one answer per language', () async {
      api
        ..answer(200, 'hola')
        ..answer(200, 'hello')
        ..failConnection()
        ..failConnection();

      await me();
      locale.locale = const Locale('en');
      await me();

      expect((await me()).data, 'hello');
      locale.locale = const Locale('es');
      expect((await me()).data, 'hola');
    });
  });

  group('a kept answer belongs to its member', () {
    test('another member does not get it', () async {
      api
        ..answer(200, 'ana data')
        ..failConnection();

      await me();
      member = 'luis';

      await expectLater(me(), throwsA(isA<DioException>()));
    });

    test('nobody signed in does not get it', () async {
      api
        ..answer(200, 'ana data')
        ..failConnection();

      await me();
      member = null;

      await expectLater(me(), throwsA(isA<DioException>()));
    });

    test('an answer that lands after the member left is not theirs', () async {
      api
        ..answer(200, 'ana data')
        ..failConnection()
        ..failConnection()
        ..failConnection();

      final inFlight = me();
      member = null;
      await inFlight;

      // Not kept at all: not even for nobody signed in.
      await expectLater(me(), throwsA(isA<DioException>()));
      member = 'luis';
      await expectLater(me(), throwsA(isA<DioException>()));
      member = 'ana';
      await expectLater(me(), throwsA(isA<DioException>()));
    });

    test('an answer nobody signed in asked for is not kept', () async {
      member = null;
      api
        ..answer(200, 'public')
        ..failConnection();

      await me();

      await expectLater(me(), throwsA(isA<DioException>()));
    });

    test('the member gets it back after coming back', () async {
      api
        ..answer(200, 'ana data')
        ..failConnection();

      await me();
      member = 'luis';
      member = 'ana';

      expect((await me()).data, 'ana data');
    });

    test('nothing is left to serve after clear', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await me();
      await cache.clear();

      await expectLater(me(), throwsA(isA<DioException>()));
    });
  });

  group('a call marked networkOnly', () {
    Future<Response<String>> fresh() =>
        client.get<String>('/v1/me', options: cache.networkOnly);

    test('is not kept', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await fresh();

      await expectLater(fresh(), throwsA(isA<DioException>()));
    });

    test('is not answered with what an ordinary call kept', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await me();

      await expectLater(fresh(), throwsA(isA<DioException>()));
    });
  });
}
