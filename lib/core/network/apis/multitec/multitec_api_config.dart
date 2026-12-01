import 'package:dio/dio.dart';
import 'package:multitec_app/core/constants/constants.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

class MultitecApiConfig {
  static const String baseUrl = Environment.multitecUrl;

  static const Duration timeout = Duration(seconds: 12);

  static Future<List<Interceptor>> getInterceptors() async => [
    await _getCacheInterceptor(),
  ];

  // The network always answers first; the last good answer is served only
  // when the request fails without a response or with a server error, never
  // for 401/403. `noCache` would store nothing, so there would be nothing to
  // fall back to. A call that needs something else passes its own
  // RequestCacheOptions, which replace these (they are not merged).
  static final CacheOptions _cacheOptions = CacheOptions(
    storeType: CacheStoreType.sembast,
    policy: CachePolicy.refreshForceCache,
    hitCacheOnNetworkFailure: true,
    hitCacheOnErrorCodes: const [500, 502, 503, 504],
    maxStale: const Duration(days: 10),
  );

  static Future<Interceptor> _getCacheInterceptor() async {
    return DioCacheInterceptorService().buildCacheInterceptor(
      options: _cacheOptions,
    );
  }
}
