import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';

/// A request a datasource refuses with a known [code]: the server cannot do
/// it yet (`not_available`), or the demo data says no (`ip_limit`).
class ApiRefusal implements Exception {
  const ApiRefusal(this.code);

  final String code;

  @override
  String toString() => 'ApiRefusal($code)';
}

/// [guardAsync] for operations a datasource may refuse: an [ApiRefusal]
/// becomes `AppFailure(code)` and is not reported as an error; anything else
/// goes through [guardAsync].
Future<Result<T, Failure>> guardRefusable<T>(
  Future<T> Function() operation, {
  String? hint,
}) async {
  try {
    return Success(await operation());
  } on ApiRefusal catch (e) {
    return Error(AppFailure(code: e.code));
  } catch (e, st) {
    return guardAsync<T>(() => Future<T>.error(e, st), hint: hint);
  }
}
