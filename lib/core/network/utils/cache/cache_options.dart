import 'package:multitec_app/core/network/utils/cache/cache.dart';

class CacheOptions {
  CacheOptions({
    required this.storeType,
    this.policy = CachePolicy.request,
    this.hitCacheOnErrorCodes = const [],
    this.hitCacheOnNetworkFailure = false,
    this.maxStale,
    this.priority = CachePriority.normal,
    this.cipher = false,
    this.encrypt,
    this.decrypt,
    this.allowPostMethod = false,
  }) : assert(
         !(cipher && (encrypt == null || decrypt == null)),
         'If cipher is enabled, both encrypt and decrypt functions must be provided',
       );

  final CacheStoreType storeType;
  final CachePolicy policy;

  /// HTTP status codes that serve stale cache when the response is an error.
  final List<int> hitCacheOnErrorCodes;

  /// Serve stale cache when the request fails without a response
  /// (timeout, connection lost).
  final bool hitCacheOnNetworkFailure;
  final Duration? maxStale;
  final CachePriority priority;
  final bool cipher;
  final Future<List<int>> Function(List<int> bytes)? encrypt;
  final Future<List<int>> Function(List<int> bytes)? decrypt;
  final bool allowPostMethod;
}
