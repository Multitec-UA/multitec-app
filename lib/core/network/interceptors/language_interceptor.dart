import 'package:dio/dio.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';

/// Tells the member API which language to answer in: `Accept-Language` and
/// `?lang=`, the two the server reads. The language is the one the member
/// chose in the app, read on each request. Texts the server has not
/// translated come back in Spanish, which is the fallback.
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._localeProvider);

  final LocaleProvider _localeProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final lang = _localeProvider.languageCode;
    options.headers['Accept-Language'] = lang;
    if (options.method == 'GET') {
      options.queryParameters = {...options.queryParameters, 'lang': lang};
    }
    handler.next(options);
  }
}
