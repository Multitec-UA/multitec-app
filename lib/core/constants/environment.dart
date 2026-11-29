import 'package:flutter/foundation.dart' show kIsWeb;

class Environment {
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const String googleMapsUrl = String.fromEnvironment('GOOGLE_MAPS_URL');
  static const String multitecUrl = String.fromEnvironment('MULTITEC_URL');
  static const String square1Url = String.fromEnvironment('SQUARE1_URL');

  /// Base URL of the member API (`--dart-define MT_API_BASE_URL=...`).
  /// Optional: see [resolveApiBaseUrl] for what an empty value means.
  static const String mtApiBaseUrl = String.fromEnvironment('MT_API_BASE_URL');

  /// The member API for the Android and iOS apps: no IAP, the server accepts
  /// only a verified Firebase ID token (`Authorization: Bearer`).
  static const String nativeApiBaseUrl = 'https://api.multitecua.com/api';

  /// `--dart-define MT_DEMO=true` runs without Firebase and signed in as a demo
  /// member: for screenshots and reviews of the design.
  static const bool demoMode = bool.fromEnvironment('MT_DEMO');

  /// `--dart-define MT_WEB_IAP=true`: the production web build served at
  /// app.multitecua.com behind Google IAP. IAP has already signed the member
  /// in, so there is no Firebase and no sign-in screen; the API is the same
  /// origin (`/api`) and the server knows who calls from the IAP token.
  static const bool webIap = bool.fromEnvironment('MT_WEB_IAP');

  /// `--dart-define MT_CLOUD=true` shows Cloud (Autodespliegue) in Servicios.
  /// Off by default: it is a beta nobody has tested, so the app does not
  /// announce it.
  static const bool cloudEnabled = bool.fromEnvironment('MT_CLOUD');

  /// Where the member API lives, or null when the app runs on demo data.
  ///
  /// - web behind IAP: the same origin, `<origin>/api`;
  /// - `MT_DEMO=true`: demo data, always (no Firebase, so no token to send);
  /// - `MT_API_BASE_URL` set: that address;
  /// - Android and iOS: [nativeApiBaseUrl]. A phone build never runs on demo
  ///   data unless it asked for `MT_DEMO`;
  /// - the plain web build without an address (local design work): demo.
  static String? resolveApiBaseUrl({
    required bool isWeb,
    required bool webIap,
    required bool demo,
    required String defined,
    required String origin,
  }) {
    if (webIap) return '$origin/api';
    if (demo) return null;
    if (defined.isNotEmpty) return defined;
    if (!isWeb) return nativeApiBaseUrl;
    return null;
  }

  static String? get _resolved => resolveApiBaseUrl(
    isWeb: kIsWeb,
    webIap: webIap,
    demo: demoMode,
    defined: mtApiBaseUrl,
    origin: webIap ? Uri.base.origin : '',
  );

  /// True when the repositories talk to the member API (never demo data).
  static bool get hasMtApi => _resolved != null;

  /// Where the member API lives; empty only on demo data.
  static String get apiBaseUrl => _resolved ?? '';

  /// IAP's own path that forgets the Google account in this browser.
  static const String iapSignOutPath = '/_gcp_iap/clear_login_cookie';
}
