import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/network/interceptors/auth_interceptor.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';

/// Client of the planned `mt-app-api` (BFF). The base URL comes from
/// `--dart-define MT_API_BASE_URL`; every request carries the Firebase ID
/// token.
class MtApiClient extends NetworkService {
  MtApiClient({required AuthService authService, String? baseUrl})
    : super(
        baseUrl: baseUrl ?? Environment.mtApiBaseUrl,
        timeout: const Duration(seconds: 12),
        interceptors: [AuthInterceptor(authService)],
      );
}
