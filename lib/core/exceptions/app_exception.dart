sealed class AppException implements Exception {
  AppException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

class AuthDomainNotAllowedException extends AppException {
  AuthDomainNotAllowedException()
    : super(
        'domain-not-allowed',
        'Solo cuentas @multitecua.com pueden acceder.',
      );
}

/// A request a datasource refuses with a known [code]: the server cannot do
/// it yet (`not_available`), or the demo data says no (`ip_limit`). It is an
/// expected answer, not an error, so it is never reported.
class ApiRefusal extends AppException {
  ApiRefusal(String code) : super(code, 'ApiRefusal($code)');
}
