import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';
import 'package:path_provider/path_provider.dart';

/// A cache interceptor and the way to empty what it stored.
class HttpCache {
  const HttpCache({
    required this.interceptor,
    required Future<void> Function() clear,
  }) : _clear = clear;

  final Interceptor interceptor;
  final Future<void> Function() _clear;

  /// Deletes every stored answer.
  Future<void> clear() => _clear();
}

abstract class CacheService {
  /// Request `extra` key. A request that carries `true` here is asked on the
  /// network as usual, but its failure always reaches the caller: no kept
  /// answer replaces it.
  static const noFallbackKey = 'cache_no_fallback';

  // ==== Common Method to Get Cache Directory ===============================
  static Future<String> getCacheDir() async {
    if (kIsWeb) {
      return '';
    }
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  /// Builds the interceptor together with the handle that empties its store.
  Future<HttpCache> buildCache({required CacheOptions options});

  Future<Interceptor> buildCacheInterceptor({required CacheOptions options});

  /// Builds Dio [Options] that override cache behavior for a single request.
  ///
  /// Attach the result to a call (e.g. `networkService.get(path, options: ...)`)
  /// to use a different policy/maxStale than the interceptor's global config.
  /// The interceptor's global store is reused.
  Options buildRequestOptions({required RequestCacheOptions options});
}
