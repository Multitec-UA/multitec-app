import 'package:flutter/foundation.dart';

@immutable
sealed class Failure {
  const Failure({this.code, this.debugMessage});
  final String? code;
  final String? debugMessage;
}

/// Generic failures
final class GenericFailure extends Failure {
  const GenericFailure({super.code, super.debugMessage});
}

/// Unexpected failures
final class UnknownFailure extends Failure {
  const UnknownFailure({super.code, super.debugMessage});
}

/// Connection or response timeout
final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.code, super.debugMessage});
}

/// Generic network errors (includes no connection)
final class NetworkFailure extends Failure {
  const NetworkFailure({super.code, super.debugMessage});
}

/// Custom exceptions (App Exceptions)
final class AppFailure extends Failure {
  const AppFailure({required super.code, super.debugMessage});
}

/// Firebase sign-in
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure({super.code, super.debugMessage});
}

final class UserNotFoundFailure extends Failure {
  const UserNotFoundFailure({super.code, super.debugMessage});
}
