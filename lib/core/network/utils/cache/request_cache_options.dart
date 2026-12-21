import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// Per-request cache overrides applied to a single network call.
///
/// The cache store registered on the Dio instance is always reused, so there
/// is no [CacheStoreType] here.
///
/// IMPORTANT: per-request options REPLACE the global cache configuration for
/// that call, they are not merged field by field. Any field left at its
/// default applies that default, it does NOT inherit the interceptor's global
/// configuration (policy, maxStale, etc.).
class RequestCacheOptions {
  const RequestCacheOptions({
    this.policy = CachePolicy.request,
    this.hitCacheOnErrorCodes = const [],
    this.hitCacheOnNetworkFailure = false,
    this.maxStale,
    this.priority = CachePriority.normal,
    this.allowPostMethod = false,
  });

  final CachePolicy policy;

  /// HTTP status codes that serve stale cache when the response is an error.
  final List<int> hitCacheOnErrorCodes;

  /// Serve stale cache when the request fails without a response
  /// (timeout, connection lost).
  final bool hitCacheOnNetworkFailure;
  final Duration? maxStale;
  final CachePriority priority;
  final bool allowPostMethod;
}
