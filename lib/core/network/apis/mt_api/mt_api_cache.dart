import 'package:dio/dio.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// The HTTP cache of the member API: what the app shows when the API cannot
/// be reached.
///
/// Every GET asks the network first. Its last good answer is served only when
/// the request fails without a response or with a server error (500, 502,
/// 503, 504), never after a 401 or a 403. This holds although the server
/// marks its answers `Cache-Control: no-store`: that header is about browsers
/// and proxies, and this store is the member's own device.
///
/// Answers are kept per member (the member is part of the key) and [clear]
/// runs when the session ends. On Android and iOS they live in a sembast
/// file inside the app's own storage; the web build keeps them in memory
/// only.
class MtApiCache {
  MtApiCache._(this._cache, this._service);

  /// [member] names the signed-in member, or null when nobody is.
  static Future<MtApiCache> create({
    String? Function()? member,
    CacheService? service,
  }) async {
    final cacheService =
        service ?? DioCacheInterceptorService(keyScope: member);
    return MtApiCache._(
      await cacheService.buildCache(options: _defaults),
      cacheService,
    );
  }

  static final CacheOptions _defaults = CacheOptions(
    storeType: CacheStoreType.sembast,
    policy: CachePolicy.refreshForceCache,
    hitCacheOnNetworkFailure: true,
    hitCacheOnErrorCodes: const [500, 502, 503, 504],
    maxStale: const Duration(days: 10),
  );

  final HttpCache _cache;
  final CacheService _service;

  Interceptor get interceptor => _cache.interceptor;

  /// Options for a GET whose answer must never come from the device: nothing
  /// is kept, and a failure reaches the caller.
  Options get networkOnly => _service.buildRequestOptions(
    options: const RequestCacheOptions(policy: CachePolicy.noCache),
  );

  /// Deletes every stored answer.
  Future<void> clear() => _cache.clear();
}
