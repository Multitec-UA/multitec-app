import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart' as dio_cache;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http_cache_sembast_store/http_cache_sembast_store.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

class DioCacheInterceptorService implements CacheService {
  /// [keyScope] names whose answers are being kept (the signed-in member). It
  /// is read on every request and becomes part of the cache key, so an answer
  /// kept for one scope is never found under another.
  DioCacheInterceptorService({String? Function()? keyScope})
    : _keyScope = keyScope;

  final String? Function()? _keyScope;

  String _key({required Uri url, Map<String, String>? headers, Object? body}) {
    final scope = _keyScope;
    return dio_cache.CacheOptions.defaultCacheKeyBuilder(
      // Nobody signed in is a scope of its own, never a shared one.
      url: scope == null ? url : url.replace(fragment: scope() ?? '-'),
    );
  }

  @override
  Future<Interceptor> buildCacheInterceptor({
    required CacheOptions options,
  }) async => (await buildCache(options: options)).interceptor;

  @override
  Future<HttpCache> buildCache({required CacheOptions options}) async {
    final store = await getStoreFromStoreType(options.storeType);
    final interceptor = dio_cache.DioCacheInterceptor(
      options: dio_cache.CacheOptions(
        store: store,
        keyBuilder: _key,
        allowPostMethod: options.allowPostMethod,
        cipher: options.cipher
            ? dio_cache.CacheCipher(
                decrypt: options.decrypt!,
                encrypt: options.encrypt!,
              )
            : null,
        hitCacheOnErrorCodes: options.hitCacheOnErrorCodes,
        hitCacheOnNetworkFailure: options.hitCacheOnNetworkFailure,
        maxStale: options.maxStale,
        policy: transformPolicy(options.policy),
        priority: transformPriority(options.priority),
      ),
    );
    return HttpCache(
      interceptor: _GuardedCache(interceptor, _keyScope),
      clear: store.clean,
    );
  }

  @override
  Options buildRequestOptions({required RequestCacheOptions options}) {
    return dio_cache.CacheOptions(
      // Null store -> the interceptor falls back to its global store.
      store: null,
      // Request options replace the global ones, the key builder included.
      keyBuilder: _key,
      policy: transformPolicy(options.policy),
      priority: transformPriority(options.priority),
      hitCacheOnErrorCodes: options.hitCacheOnErrorCodes,
      hitCacheOnNetworkFailure: options.hitCacheOnNetworkFailure,
      maxStale: options.maxStale,
      allowPostMethod: options.allowPostMethod,
    ).toOptions();
  }

  Future<dio_cache.CacheStore> getStoreFromStoreType(
    CacheStoreType type,
  ) async {
    switch (type) {
      case CacheStoreType.sembast:
        // The web build keeps answers only for the session: nothing of the
        // member API is left in the browser's IndexedDB.
        if (kIsWeb) return dio_cache.MemCacheStore();
        return SembastCacheStore(storePath: await CacheService.getCacheDir());
      case CacheStoreType.memory:
        return dio_cache.MemCacheStore();
    }
  }

  dio_cache.CachePolicy transformPolicy(CachePolicy policy) {
    switch (policy) {
      case CachePolicy.forceCache:
        return dio_cache.CachePolicy.forceCache;
      case CachePolicy.refreshForceCache:
        return dio_cache.CachePolicy.refreshForceCache;
      case CachePolicy.noCache:
        return dio_cache.CachePolicy.noCache;
      case CachePolicy.refresh:
        return dio_cache.CachePolicy.refresh;
      case CachePolicy.request:
        return dio_cache.CachePolicy.request;
    }
  }

  dio_cache.CachePriority transformPriority(CachePriority priority) {
    switch (priority) {
      case CachePriority.low:
        return dio_cache.CachePriority.low;
      case CachePriority.normal:
        return dio_cache.CachePriority.normal;
      case CachePriority.high:
        return dio_cache.CachePriority.high;
    }
  }
}

/// Decides what the cache may see.
///
/// With a scope, an answer reaches the cache only while the scope that asked
/// for it is still the current one. An answer that lands after the member
/// left (or that nobody signed in asked for) is neither kept nor replaced by
/// a kept one, so nothing is ever stored for the signed-out scope.
///
/// A failure of a request marked [CacheService.noFallbackKey] never reaches
/// the cache, so it is never replaced by a kept answer.
class _GuardedCache extends Interceptor {
  _GuardedCache(this._cache, this._scope);

  final Interceptor _cache;
  final String? Function()? _scope;

  static const _askedBy = 'cache_scope';

  bool _stillTheirs(RequestOptions request) {
    final scope = _scope;
    if (scope == null) return true;
    final now = scope();
    return now != null && now == request.extra[_askedBy];
  }

  bool _mayFallBack(RequestOptions request) =>
      request.extra[CacheService.noFallbackKey] != true;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final scope = _scope;
    if (scope != null) options.extra[_askedBy] = scope();
    _cache.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) => _stillTheirs(response.requestOptions)
      ? _cache.onResponse(response, handler)
      : handler.next(response);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) =>
      _stillTheirs(err.requestOptions) && _mayFallBack(err.requestOptions)
      ? _cache.onError(err, handler)
      : handler.next(err);
}
