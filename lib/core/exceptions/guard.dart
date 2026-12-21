import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/error_reporter.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_mapper.dart';

Future<Result<T, Failure>> guardAsync<T>(
  Future<T> Function() operation, {
  String? hint,
}) async {
  try {
    final value = await operation();
    return Success(value);
  } catch (e, st) {
    // A refusal is an expected answer, not an error to report.
    if (e is! ApiRefusal) {
      ErrorReporter().report(e, stackTrace: st, hint: hint);
    }

    final failure = const FailureMapper().map(e);

    return Error(failure);
  }
}

/// The synchronous version, for local caches and parsing.
Result<T, Failure> guardSync<T>(T Function() operation, {String? hint}) {
  try {
    final value = operation();
    return Success(value);
  } catch (e, st) {
    // A refusal is an expected answer, not an error to report.
    if (e is! ApiRefusal) {
      ErrorReporter().report(e, stackTrace: st, hint: hint);
    }

    final failure = const FailureMapper().map(e);

    return Error(failure);
  }
}
