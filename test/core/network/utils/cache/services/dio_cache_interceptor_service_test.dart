import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart'
    show MemCacheStore;
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// Answers each request with the next queued step: a status code with a body,
/// or a connection failure.
class _ScriptedAdapter implements HttpClientAdapter {
  final List<Object> steps = [];
  int calls = 0;

  void answer(int status, String body) => steps.add((status, body));
  void failConnection() => steps.add(#offline);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    final step = steps.removeAt(0);
    if (step case (final int status, final String body)) {
      return ResponseBody.fromBytes(
        utf8.encode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.textPlainContentType],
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

void main() {
  final service = DioCacheInterceptorService();
  late _ScriptedAdapter adapter;

  Future<Dio> dioWith(CacheOptions options) async {
    adapter = _ScriptedAdapter();
    return Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(await service.buildCacheInterceptor(options: options));
  }

  const fallbackCodes = [500, 502, 503, 504];

  CacheOptions staleOnFailure() => CacheOptions(
    storeType: CacheStoreType.memory,
    policy: CachePolicy.refreshForceCache,
    hitCacheOnNetworkFailure: true,
    hitCacheOnErrorCodes: fallbackCodes,
    maxStale: const Duration(days: 1),
  );

  group('store type', () {
    test('memory builds an in-memory store', () async {
      final store = await service.getStoreFromStoreType(CacheStoreType.memory);

      expect(store, isA<MemCacheStore>());
    });
  });

  group('global options', () {
    test('a fresh answer always wins over the cached one', () async {
      final dio = await dioWith(staleOnFailure());
      adapter
        ..answer(200, 'first')
        ..answer(200, 'second');

      await dio.get<String>('/events');
      final second = await dio.get<String>('/events');

      expect(second.data, 'second');
      expect(adapter.calls, 2);
    });

    test('a connection failure serves the last good answer', () async {
      final dio = await dioWith(staleOnFailure());
      adapter
        ..answer(200, 'first')
        ..failConnection();

      await dio.get<String>('/events');
      final second = await dio.get<String>('/events');

      expect(second.data, 'first');
    });

    test('a listed server error serves the last good answer', () async {
      final dio = await dioWith(staleOnFailure());
      adapter
        ..answer(200, 'first')
        ..answer(503, 'down');

      await dio.get<String>('/events');
      final second = await dio.get<String>('/events');

      expect(second.data, 'first');
    });

    test('401 and 403 are never hidden behind cached data', () async {
      final dio = await dioWith(staleOnFailure());
      adapter
        ..answer(200, 'first')
        ..answer(401, 'who')
        ..answer(403, 'no');

      await dio.get<String>('/events');

      for (final status in [401, 403]) {
        await expectLater(
          dio.get<String>('/events'),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'status',
              status,
            ),
          ),
        );
      }
    });

    test('without the network-failure fallback the failure surfaces', () async {
      final dio = await dioWith(
        CacheOptions(
          storeType: CacheStoreType.memory,
          policy: CachePolicy.refreshForceCache,
        ),
      );
      adapter
        ..answer(200, 'first')
        ..failConnection();

      await dio.get<String>('/events');

      await expectLater(
        dio.get<String>('/events'),
        throwsA(isA<DioException>()),
      );
    });

    test(
      'noCache stores nothing, so there is nothing to fall back to',
      () async {
        final dio = await dioWith(
          CacheOptions(
            storeType: CacheStoreType.memory,
            policy: CachePolicy.noCache,
            hitCacheOnNetworkFailure: true,
          ),
        );
        adapter
          ..answer(200, 'first')
          ..failConnection();

        await dio.get<String>('/events');

        await expectLater(
          dio.get<String>('/events'),
          throwsA(isA<DioException>()),
        );
      },
    );
  });

  group('request options', () {
    test('forceCache on one call answers from the cache, no network', () async {
      final dio = await dioWith(staleOnFailure());
      adapter.answer(200, 'first');
      final cached = service.buildRequestOptions(
        options: const RequestCacheOptions(policy: CachePolicy.forceCache),
      );

      await dio.get<String>('/links');
      final second = await dio.get<String>('/links', options: cached);

      expect(second.data, 'first');
      expect(adapter.calls, 1);
    });

    test('they replace the global options, they do not merge', () async {
      final dio = await dioWith(staleOnFailure());
      adapter
        ..answer(200, 'first')
        ..failConnection();
      // Defaults: no network-failure fallback, although the global has it.
      final override = service.buildRequestOptions(
        options: const RequestCacheOptions(
          policy: CachePolicy.refreshForceCache,
        ),
      );

      await dio.get<String>('/links');

      await expectLater(
        dio.get<String>('/links', options: override),
        throwsA(isA<DioException>()),
      );
    });

    test('one call can opt into the fallback on its own', () async {
      final dio = await dioWith(
        CacheOptions(
          storeType: CacheStoreType.memory,
          policy: CachePolicy.refreshForceCache,
        ),
      );
      adapter
        ..answer(200, 'first')
        ..answer(502, 'bad gateway');
      final override = service.buildRequestOptions(
        options: const RequestCacheOptions(
          policy: CachePolicy.refreshForceCache,
          hitCacheOnErrorCodes: [502],
          maxStale: Duration(days: 1),
        ),
      );

      await dio.get<String>('/links', options: override);
      final second = await dio.get<String>('/links', options: override);

      expect(second.data, 'first');
    });
  });
}
