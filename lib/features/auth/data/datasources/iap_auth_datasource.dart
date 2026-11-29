import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:multitec_app/features/user/data/dtos/user_dto.dart';
import 'package:url_launcher/url_launcher.dart';

/// The web build behind Google IAP: IAP signed the member in before the page
/// loaded, so the app is always signed in and knows nothing about the
/// account. Who the member is comes from `/api/v1/me`, which the server
/// answers from the verified IAP token. Signing out goes to IAP's own path.
class IapAuthDataSource implements FirebaseAuthDataSource {
  IapAuthDataSource({Future<bool> Function(Uri)? openSelf})
    : _openSelf = openSelf ?? _defaultOpenSelf;

  final Future<bool> Function(Uri) _openSelf;

  static Future<bool> _defaultOpenSelf(Uri url) =>
      launchUrl(url, webOnlyWindowName: '_self');

  /// Where sign out sends the browser.
  static Uri get signOutUrl => Uri.base.resolve(Environment.iapSignOutPath);

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signOut() async {
    await _openSelf(signOutUrl);
  }

  @override
  UserDTO? getCurrentUser() => const UserDTO(id: 'iap', name: '', email: '');

  @override
  Stream<firebase_auth.User?> authStateChanges() =>
      const Stream<firebase_auth.User?>.empty();

  @override
  Stream<String?> idTokenChanges() => const Stream<String?>.empty();

  @override
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async => null;
}
