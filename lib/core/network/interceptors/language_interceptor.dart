import 'package:dio/dio.dart';

/// The language the member chose in the app, for the server's own texts
/// (service names, links, notices). Spanish until the app says otherwise.
abstract final class AppLanguage {
  static String code = 'es';
}

/// Tells the member API which language to answer in: `Accept-Language` and
/// `?lang=`, the two the server reads. Texts the server has not translated
/// come back in Spanish, which is the fallback.
class LanguageInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final lang = AppLanguage.code;
    options.headers['Accept-Language'] = lang;
    if (options.method == 'GET') {
      options.queryParameters = {...options.queryParameters, 'lang': lang};
    }
    handler.next(options);
  }
}
