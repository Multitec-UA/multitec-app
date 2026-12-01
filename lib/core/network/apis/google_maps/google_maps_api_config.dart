import 'package:dio/dio.dart';
import 'package:multitec_app/core/constants/constants.dart';
import 'package:multitec_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

class GoogleMapsApiConfig {
  static const String baseUrl = Environment.googleMapsUrl;

  static const String apiKey = Environment.googleMapsApiKey;

  static const String apiKeyChannelMethod =
      ApiConstants.setGoogleMapsApiKeyMethod;

  static const Duration timeout = Duration(seconds: 12);

  static Future<List<Interceptor>> getInterceptors() async => [
    await _getCacheInterceptor(),
    _getApiKeyInterceptor(),
  ];

  static final CacheOptions _cacheOptions = CacheOptions(
    storeType: CacheStoreType.sembast,
    policy: CachePolicy.forceCache,
    hitCacheOnErrorCodes: const [500, 502, 503, 504],
    maxStale: const Duration(days: 10),
  );

  static Future<Interceptor> _getCacheInterceptor() async {
    return DioCacheInterceptorService().buildCacheInterceptor(
      options: _cacheOptions,
    );
  }

  static Interceptor _getApiKeyInterceptor() {
    return const ApiKeyInterceptor(apiKey);
  }
}
