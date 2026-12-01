import 'package:dio/dio.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// The HTTP cache of the member API.
///
/// By default it obeys the server. The server marks every API answer
/// `Cache-Control: no-store` ("personal answers are never cached"), so
/// nothing is stored unless the server relaxes an endpoint or a call opts in
/// with [keepForOffline].
///
/// On Android and iOS the answers live in a sembast file; the web build keeps
/// them in memory only. [clear] runs when the session ends.
class MtApiCache {
  MtApiCache._(this._cache, this._service);

  static Future<MtApiCache> create({CacheService? service}) async {
    final cacheService = service ?? DioCacheInterceptorService();
    return MtApiCache._(
      await cacheService.buildCache(options: _defaults),
      cacheService,
    );
  }

  static const _serverErrors = [500, 502, 503, 504];
  static const _maxStale = Duration(days: 10);

  static final CacheOptions _defaults = CacheOptions(
    storeType: CacheStoreType.sembast,
    // `request` follows the response's Cache-Control; the default policy of
    // the package, written down because the rest of the class relies on it.
    // ignore: avoid_redundant_argument_values
    policy: CachePolicy.request,
    // No fallback on failure here: a call that did not opt in must never be
    // answered with what an opted-in call to the same address kept.
    maxStale: _maxStale,
  );

  final HttpCache _cache;
  final CacheService _service;

  Interceptor get interceptor => _cache.interceptor;

  /// Options for a GET whose answer may stay on the device although the
  /// server says `no-store`: the network always answers first, and the last
  /// good answer is served only when the request fails without a response or
  /// with a server error (never for 401 or 403).
  ///
  /// Meant for content that is the same for every member; personal answers
  /// (profile, membership, seats) should keep the default.
  Options get keepForOffline => _service.buildRequestOptions(
    options: const RequestCacheOptions(
      policy: CachePolicy.refreshForceCache,
      hitCacheOnNetworkFailure: true,
      hitCacheOnErrorCodes: _serverErrors,
      maxStale: _maxStale,
    ),
  );

  /// Deletes every stored answer.
  Future<void> clear() => _cache.clear();
}
