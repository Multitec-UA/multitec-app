import 'dart:async';

import 'package:multitec_app/core/network/token_source.dart';
import 'package:multitec_app/features/auth/domain/enums/authentication_status.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';

/// Who is signed in, for the router and the API client.
///
/// Pure Dart: it follows [AuthRepository]'s streams and exposes the status
/// as a stream; the router adapts it to a `Listenable` in `core/router`.
class AuthService implements TokenSource {
  AuthService(this._repository);

  final AuthRepository _repository;

  // Sync, so listeners see a change as soon as it happens, as the
  // `ValueNotifier` this replaces did.
  final StreamController<AuthenticationStatus> _statusChanges =
      StreamController<AuthenticationStatus>.broadcast(sync: true);
  AuthenticationStatus _status = AuthenticationStatus.unknown;
  String? _token;
  StreamSubscription<String?>? _tokenSub;
  StreamSubscription<bool>? _authSub;

  AuthenticationStatus get status => _status;

  /// Each status change, once (a repeated value is not emitted).
  Stream<AuthenticationStatus> get statusChanges => _statusChanges.stream;

  String? get token => _token;
  bool get isAuthenticated => _status == AuthenticationStatus.authenticated;

  /// A valid ID token for the member API, or null when signed out.
  ///
  /// Asks the provider every time: it hands back the cached token while it
  /// is valid and refreshes it when it has expired (1 h), so a request never
  /// leaves with a stale token. [forceRefresh] skips the cache (after the
  /// server answered 401). Falls back to the last token seen when the call
  /// itself fails (no network for the refresh).
  @override
  Future<String?> freshToken({bool forceRefresh = false}) async {
    final result = await _repository.idToken(forceRefresh: forceRefresh);
    return result.when((fresh) {
      if (fresh != null) _token = fresh;
      return fresh;
    }, (_) => forceRefresh ? null : _token);
  }

  void _setStatus(AuthenticationStatus value) {
    if (value == _status) return;
    _status = value;
    _statusChanges.add(value);
  }

  Future<void> initialize() async {
    _setStatus(
      _repository.isSignedIn
          ? AuthenticationStatus.authenticated
          : AuthenticationStatus.unauthenticated,
    );

    // Keep the status in step with sign in and sign out.
    await _authSub?.cancel();
    _authSub = _repository.signedInChanges().listen((signedIn) {
      if (signedIn) {
        _setStatus(AuthenticationStatus.authenticated);
      } else {
        _token = null;
        _setStatus(AuthenticationStatus.unauthenticated);
      }
    });

    // Keep the last token in memory.
    await _tokenSub?.cancel();
    _tokenSub = _repository.idTokenChanges().listen((fresh) {
      _token = fresh;
    });
  }

  void dispose() {
    _tokenSub?.cancel();
    _authSub?.cancel();
    _statusChanges.close();
  }
}
