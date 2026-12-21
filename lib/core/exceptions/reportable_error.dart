import 'package:dio/dio.dart';

/// [error] as it may leave the device or reach a log: the same kind of
/// error and message, without the values it carried.
///
/// A malformed answer of the member API can hold a member's name, email,
/// payment data or token. Parse errors keep what went wrong and where (the
/// message, field names, types), never the text that failed to parse:
///
/// - a [FormatException] loses its `source` and `offset` (for a body Dio
///   could not decode, the source is the whole body);
/// - an [ArgumentError] loses its invalid value, keeping its name;
/// - a [DioException] keeps its kind and message; the error inside is made
///   reportable too, and the response body is left out.
///
/// A `TypeError` from a DTO's `fromJson` names types only, so it passes
/// unchanged.
Object reportableError(Object error) => switch (error) {
  DioException() => DioException(
    requestOptions: error.requestOptions,
    type: error.type,
    error: error.error == null ? null : reportableError(error.error!),
    stackTrace: error.stackTrace,
    message: error.message,
  ),
  FormatException(:final message) => FormatException(message),
  ArgumentError(:final name, :final message, invalidValue: final Object _)
      when error is! RangeError =>
    ArgumentError(
      '${message ?? 'Invalid argument'}${name == null ? '' : ' ($name)'}',
    ),
  _ => error,
};
