import 'package:dio/dio.dart';
import 'package:multitec_app/core/network/utils/cache/cache.dart';

/// Hands out the current ID token, or null while signed out. [forceRefresh]
/// skips any cached token (the server said the last one was not valid).
///
/// A function instead of the auth service keeps the network layer free of
/// the auth feature.
typedef AuthTokenProvider = Future<String?> Function({bool forceRefresh});

/// Adds `Authorization: Bearer <Firebase ID token>` to every member API call
/// of the Android and iOS apps (never used behind IAP on the web).
///
/// The token is asked for on each request, so an expired one is refreshed
/// before it leaves. If the server still answers 401 (revoked or rotated
/// token), the request is retried ONCE with a forced refresh. A retry that
/// fails reaches the caller as it failed (a second 401, another status, no
/// network), marked so that no kept answer replaces it: the server has not
/// accepted this session yet. The token is never logged.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._freshToken, {Dio? retryClient})
    : _retryClient = retryClient;

  final AuthTokenProvider _freshToken;
  final Dio? _retryClient;

  static const _retried = 'mt_auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _freshToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || request.extra[_retried] == true) {
      return handler.next(err);
    }
    final token = await _freshToken(forceRefresh: true);
    if (token == null || token.isEmpty) return handler.next(err);

    request
      ..extra[_retried] = true
      ..headers['Authorization'] = 'Bearer $token';
    try {
      final response = await (_retryClient ?? Dio()).fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (second) {
      // The caller gets the real failure. The mark stops the cache, placed
      // after this interceptor, from answering with kept data for a session
      // the server rejected a moment ago.
      second.requestOptions.extra[CacheService.noFallbackKey] = true;
      handler.next(second);
    }
  }
}
