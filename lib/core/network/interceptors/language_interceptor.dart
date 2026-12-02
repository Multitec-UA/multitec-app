import 'package:dio/dio.dart';

/// Tells the member API which language to answer in: `Accept-Language` and
/// `?lang=`, the two the server reads. Texts the server has not translated
/// come back in Spanish, which is the fallback.
///
/// [_languageCode] is read on every request, so a language switch applies to
/// the next call without rebuilding the client.
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._languageCode);

  /// The language the member chose in the app (`es`, `en`).
  final String Function() _languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final lang = _languageCode();
    options.headers['Accept-Language'] = lang;
    if (options.method == 'GET') {
      options.queryParameters = {...options.queryParameters, 'lang': lang};
    }
    handler.next(options);
  }
}
