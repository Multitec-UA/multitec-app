import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/exceptions/reportable_error.dart';

class ErrorReporter {
  factory ErrorReporter() => _instance;
  ErrorReporter._();
  static final ErrorReporter _instance = ErrorReporter._();

  void report(
    Object error, {
    StackTrace? stackTrace,
    String? hint,
    bool fatal = false,
  }) {
    // Nothing personal leaves through a report: see [reportableError].
    final reportable = reportableError(error);
    if (kDebugMode) {
      debugPrint('[HINT] $hint\n$reportable\n$stackTrace');
    }

    if (_isRunningTest) return;

    //_reportToSentry(reportable, stackTrace, hint: hint);

    if (fatal) {
      //_reportToCrashlytics(reportable, stackTrace, hint: hint, fatal: fatal);
    }
  }

  // void _reportToSentry(Object error, StackTrace? stackTrace, {String? hint}) {
  //   Sentry.captureException(error, stackTrace: stackTrace, hint: hint);
  // }

  // void _reportToCrashlitics(Object error, StackTrace? stackTrace, {String? hint}) {
  //   FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true, reason: hint)
  // }

  bool get _isRunningTest {
    return !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  }
}
