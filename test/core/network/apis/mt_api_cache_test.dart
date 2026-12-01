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

  setUp(() async {
    cache = await MtApiCache.create(service: _InMemoryService());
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

  group('by default the client obeys the server', () {
    test(
      'a no-store answer is not kept: offline, the failure surfaces',
      () async {
        api
          ..answer(200, 'me')
          ..failConnection();

        await client.get<String>('/v1/me');

        await expectLater(
          client.get<String>('/v1/me'),
          throwsA(isA<DioException>()),
        );
      },
    );

    test('every call still reaches the network', () async {
      api
        ..answer(200, 'first')
        ..answer(200, 'second');

      await client.get<String>('/v1/me');
      final second = await client.get<String>('/v1/me');

      expect(second.data, 'second');
      expect(api.seen, hasLength(2));
    });
  });

  group('a call that opts in with keepForOffline', () {
    Future<Response<String>> links() =>
        client.get<String>('/v1/links', options: cache.keepForOffline);

    test('gets the fresh answer while the network works', () async {
      api
        ..answer(200, 'first')
        ..answer(200, 'second');

      await links();

      expect((await links()).data, 'second');
    });

    test('gets the last good answer on a connection failure', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await links();

      expect((await links()).data, 'first');
    });

    test('gets the last good answer on a server error', () async {
      api
        ..answer(200, 'first')
        ..answer(503, 'down');

      await links();

      expect((await links()).data, 'first');
    });

    test('never hides a 403 behind the kept answer', () async {
      api
        ..answer(200, 'first')
        ..answer(403, 'no');

      await links();

      await expectLater(
        links(),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            403,
          ),
        ),
      );
    });

    test('keeps one answer per language', () async {
      api
        ..answer(200, 'hola')
        ..answer(200, 'hello')
        ..failConnection()
        ..failConnection();

      await links();
      locale.locale = const Locale('en');
      await links();

      expect((await links()).data, 'hello');
      locale.locale = const Locale('es');
      expect((await links()).data, 'hola');
    });

    test(
      'does not lend its kept answer to a call that did not opt in',
      () async {
        api
          ..answer(200, 'first')
          ..failConnection();

        await links();

        await expectLater(
          client.get<String>('/v1/links'),
          throwsA(isA<DioException>()),
        );
      },
    );

    test('has nothing left to serve after clear', () async {
      api
        ..answer(200, 'first')
        ..failConnection();

      await links();
      await cache.clear();

      await expectLater(links(), throwsA(isA<DioException>()));
    });
  });
}
