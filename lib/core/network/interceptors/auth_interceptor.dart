import 'package:dio/dio.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';

/// Adds `Authorization: Bearer <Firebase ID token>` to every member API call
/// of the Android and iOS apps (never used behind IAP on the web).
///
/// The token is asked for on each request, so an expired one is refreshed
/// before it leaves. If the server still answers 401 (revoked or rotated
/// token), the request is retried ONCE with a forced refresh; a second 401
/// reaches the caller as before. The token is never logged.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._authService, {Dio? retryClient})
    : _retryClient = retryClient;

  final AuthService _authService;
  final Dio? _retryClient;

  static const _retried = 'mt_auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _authService.freshToken();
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
    final token = await _authService.freshToken(forceRefresh: true);
    if (token == null || token.isEmpty) return handler.next(err);

    request
      ..extra[_retried] = true
      ..headers['Authorization'] = 'Bearer $token';
    try {
      final response = await (_retryClient ?? Dio()).fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (second) {
      handler.next(second);
    }
  }
}
