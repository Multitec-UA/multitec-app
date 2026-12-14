import 'dart:async';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/dtos/auth_user_dto.dart';
import 'package:url_launcher/url_launcher.dart';

/// The web build behind Google IAP: IAP signed the member in before the page
/// loaded, so the app is always signed in and knows nothing about the
/// account. Who the member is comes from `/api/v1/me`, which the server
/// answers from the verified IAP token. Signing out goes to IAP's own path.
class IapAuthDataSource implements AuthRemoteDataSource {
  IapAuthDataSource({Future<bool> Function(Uri)? openSelf})
    : _openSelf = openSelf ?? _defaultOpenSelf;

  final Future<bool> Function(Uri) _openSelf;

  static Future<bool> _defaultOpenSelf(Uri url) =>
      launchUrl(url, webOnlyWindowName: '_self');

  /// Where sign out sends the browser.
  static Uri get signOutUrl => Uri.base.resolve(Environment.iapSignOutPath);

  /// IAP signed the member in already: no popup, no redirect.
  @override
  bool get signsInWithPopup => false;

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signInWithGooglePopup() async {}

  @override
  Future<void> signInWithGoogleRedirect() async {}

  @override
  Future<void> signOut() async {
    await _openSelf(signOutUrl);
  }

  @override
  AuthUserDto? currentUser() =>
      const AuthUserDto(id: 'iap', name: '', email: '');

  @override
  Stream<AuthUserDto?> userChanges() => const Stream<AuthUserDto?>.empty();

  @override
  Stream<String?> idTokenChanges() => const Stream<String?>.empty();

  @override
  Future<String?> getIdTokenOnce({bool forceRefresh = false}) async => null;

  /// The web build shows the server's same-origin copy instead.
  @override
  String? devicePhoto() => null;
}
