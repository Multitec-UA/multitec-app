import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';

abstract class AuthRepository {
  Future<Result<Unit, Failure>> signInWithGoogle();
  Future<Result<Unit, Failure>> signOut();

  /// Whether someone is signed in right now.
  bool get isSignedIn;

  /// Emits true on sign in and false on sign out.
  Stream<bool> signedInChanges();

  /// Each new ID token, or null when signed out.
  Stream<String?> idTokenChanges();

  /// An ID token for the member API, or null when signed out. The provider
  /// hands back its cached token while valid and refreshes it when expired;
  /// [forceRefresh] skips the cache. A failure when the provider cannot be
  /// reached, so the caller decides the fallback.
  Future<Result<String?, Failure>> idToken({bool forceRefresh = false});
}
