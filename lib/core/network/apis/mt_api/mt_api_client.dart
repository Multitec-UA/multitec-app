import 'package:dio/dio.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';
import 'package:multitec_app/core/network/interceptors/auth_interceptor.dart';
import 'package:multitec_app/core/network/interceptors/language_interceptor.dart';
import 'package:multitec_app/core/network/network_service.dart';

/// Client of the member API. In the web build behind IAP the API is the same
/// origin and the browser sends the IAP cookie, so no token is added; in the
/// native apps every request carries the Firebase ID token.
class MtApiClient extends NetworkService {
  MtApiClient({
    required AuthTokenProvider tokenProvider,
    required LocaleProvider localeProvider,
    Interceptor? cache,
    String? baseUrl,
    // Tests answer the requests themselves.
    super.httpClientAdapter,
  }) : super(
         baseUrl: baseUrl ?? Environment.apiBaseUrl,
         timeout: const Duration(seconds: 12),
         // IAP answers an expired session with 401 instead of a redirect to
         // the Google sign-in page when it sees this header.
         headers: Environment.webIap
             ? const {'X-Requested-With': 'XMLHttpRequest'}
             : null,
         interceptors: [
           LanguageInterceptor(localeProvider),
           if (!Environment.webIap) AuthInterceptor(tokenProvider),
           // Last, so its key holds the `?lang` the language interceptor adds.
           ?cache,
         ],
       );
}
