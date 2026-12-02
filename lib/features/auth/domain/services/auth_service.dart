import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/exceptions/error_reporter.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/auth/domain/enums/autentication_status.dart';

class AuthService {
  AuthService(
    this._authRemoteDataSource, {
    Future<void> Function()? onSignedOut,
    ErrorReporter? reporter,
  }) : _onSignedOut = onSignedOut,
       _reporter = reporter ?? ErrorReporter();

  final FirebaseAuthDataSource _authRemoteDataSource;

  /// Runs each time the session ends, whoever ended it (the member, or
  /// Firebase after a revoked or deleted account).
  final Future<void> Function()? _onSignedOut;
  final ErrorReporter _reporter;

  final ValueNotifier<AuthenticationStatus> _statusNotifier = ValueNotifier(
    AuthenticationStatus.unknown,
  );
  String? _token;
  StreamSubscription<String?>? _tokenSub;
  StreamSubscription<dynamic>? _authSub;

  // Getters
  AuthenticationStatus get status => _statusNotifier.value;
  String? get token => _token;
  ValueListenable<AuthenticationStatus> get statusListenable => _statusNotifier;
  bool get isAuthenticated =>
      _statusNotifier.value == AuthenticationStatus.authenticated;

  /// A valid ID token for the member API, or null when signed out.
  ///
  /// Asks Firebase every time: `getIdToken()` hands back the cached token
  /// while it is valid and refreshes it when it has expired (1 h), so a
  /// request never leaves with a stale token. [forceRefresh] skips the cache
  /// (after the server answered 401). Falls back to the last token seen when
  /// the call itself fails (no network for the refresh).
  Future<String?> freshToken({bool forceRefresh = false}) async {
    try {
      final fresh = await _authRemoteDataSource.getIdTokenOnce(
        forceRefresh: forceRefresh,
      );
      if (fresh != null) _token = fresh;
      return fresh;
    } on Object {
      return forceRefresh ? null : _token;
    }
  }

  // Setter to update authentication status reactively
  set status(AuthenticationStatus value) {
    _statusNotifier.value = value;
  }

  Future<void> initialize() async {
    // Determine initial status using FirebaseAuth
    final currentUser = _authRemoteDataSource.getCurrentUser();
    if (currentUser != null) {
      status = AuthenticationStatus.authenticated;
    } else {
      status = AuthenticationStatus.unauthenticated;
    }

    // Subscribe to auth state changes to keep status updated
    await _authSub?.cancel();
    _authSub = _authRemoteDataSource.authStateChanges().listen((user) {
      if (user != null) {
        status = AuthenticationStatus.authenticated;
      } else {
        _token = null;
        status = AuthenticationStatus.unauthenticated;
        unawaited(_runSignedOut());
      }
    });

    // Subscribe to ID token changes to maintain a fresh token in memory
    await _tokenSub?.cancel();
    _tokenSub = _authRemoteDataSource.idTokenChanges().listen((freshToken) {
      _token = freshToken;
    });
  }

  /// A cleanup that fails, in any way, must not break the auth state: the
  /// member is signed out either way. The failure is reported, because what
  /// the cleanup was to remove may still be on the device.
  Future<void> _runSignedOut() async {
    try {
      await _onSignedOut?.call();
    } on Object catch (error, stackTrace) {
      _reporter.report(
        error,
        stackTrace: stackTrace,
        hint: 'AuthService: cleanup after the session ended',
      );
    }
  }

  void dispose() {
    _tokenSub?.cancel();
    _authSub?.cancel();
    _statusNotifier.dispose();
  }
}
