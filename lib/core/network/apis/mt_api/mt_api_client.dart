import 'package:dio/dio.dart';
import 'package:multitec_app/core/network/interceptors/auth_interceptor.dart';
import 'package:multitec_app/core/network/interceptors/language_interceptor.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/network/token_source.dart';

/// Client of the member API. In the web build behind IAP the API is the same
/// origin and the browser sends the IAP cookie, so no token is added; in the
/// native apps every request carries the Firebase ID token. `webIap` says
/// which of the two this build is.
class MtApiClient extends NetworkService {
  MtApiClient({
    required TokenSource tokens,
    required String Function() languageCode,
    required super.baseUrl,
    required bool webIap,
    Interceptor? cache,
    // Tests answer the requests themselves.
    super.httpClientAdapter,
  }) : super(
         timeout: const Duration(seconds: 12),
         // IAP answers an expired session with 401 instead of a redirect to
         // the Google sign-in page when it sees this header.
         headers: webIap ? const {'X-Requested-With': 'XMLHttpRequest'} : null,
         interceptors: [
           LanguageInterceptor(languageCode),
           if (!webIap) AuthInterceptor(tokens),
           // Last, so its key holds the `?lang` the language interceptor adds.
           ?cache,
         ],
       );
}
