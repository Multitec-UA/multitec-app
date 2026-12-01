import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';
import 'package:multitec_app/core/network/interceptors/auth_interceptor.dart';
import 'package:multitec_app/core/network/interceptors/language_interceptor.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';

/// Client of the member API. In the web build behind IAP the API is the same
/// origin and the browser sends the IAP cookie, so no token is added; in the
/// native apps every request carries the Firebase ID token.
class MtApiClient extends NetworkService {
  MtApiClient({
    required AuthService authService,
    required LocaleProvider localeProvider,
    String? baseUrl,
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
           if (!Environment.webIap) AuthInterceptor(authService),
         ],
       );
}
