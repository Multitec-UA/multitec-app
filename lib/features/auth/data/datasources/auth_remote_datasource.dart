import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/features/auth/data/dtos/auth_user_dto.dart';

/// Google sign-in through Firebase. No Firebase type leaves this class: the
/// account comes out as an [AuthUserDto].
class AuthRemoteDataSource {
  /// [isWeb] says whether sign-in goes through a browser popup; it defaults
  /// to the platform, so a test can choose either path.
  AuthRemoteDataSource({FirebaseAuth? firebaseAuth, bool isWeb = kIsWeb})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _isWeb = isWeb;

  final FirebaseAuth _firebaseAuth;
  final bool _isWeb;

  /// True on the web: sign in with [signInWithGooglePopup], and with
  /// [signInWithGoogleRedirect] when the popup fails. Elsewhere, use
  /// [signInWithGoogle].
  bool get signsInWithPopup => _isWeb;

  /// The platform's Google sign-in (not the web).
  Future<void> signInWithGoogle() async {
    final cred = await _firebaseAuth.signInWithProvider(GoogleAuthProvider());
    await _enforceAllowedDomainOrSignOut(cred.user);
  }

  /// The web's Google popup. Throws when the popup fails or the account is
  /// not a club account.
  Future<void> signInWithGooglePopup() async {
    final cred = await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
    await _enforceAllowedDomainOrSignOut(cred.user);
  }

  /// The web's full-page Google sign-in; the page leaves the app.
  Future<void> signInWithGoogleRedirect() =>
      _firebaseAuth.signInWithRedirect(GoogleAuthProvider());

  Future<void> _enforceAllowedDomainOrSignOut(User? user) async {
    final email = user?.email?.toLowerCase() ?? '';
    final valid = email.isNotEmpty && email.endsWith('@multitecua.com');

    if (!valid) {
      await _firebaseAuth.signOut();
      throw AuthDomainNotAllowedException();
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// The signed-in account, or null.
  AuthUserDto? currentUser() => _toDto(_firebaseAuth.currentUser);

  /// The account on each sign in, null on each sign out.
  Stream<AuthUserDto?> userChanges() =>
      _firebaseAuth.authStateChanges().map(_toDto);

  /// Each new ID token, or null when signed out.
  Stream<String?> idTokenChanges() => _firebaseAuth.idTokenChanges().asyncMap(
    (u) async => u == null ? null : await u.getIdToken(),
  );

  /// A fresh ID token once, or null when signed out.
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  /// The phone's own Google photo of the signed-in account, if any.
  String? devicePhoto() => _firebaseAuth.currentUser?.photoURL;

  static AuthUserDto? _toDto(User? user) => user == null
      ? null
      : AuthUserDto(
          id: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL,
        );
}
