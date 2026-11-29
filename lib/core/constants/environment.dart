class Environment {
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const String googleMapsUrl = String.fromEnvironment('GOOGLE_MAPS_URL');
  static const String multitecUrl = String.fromEnvironment('MULTITEC_URL');
  static const String square1Url = String.fromEnvironment('SQUARE1_URL');

  /// Base URL of the member API (`--dart-define MT_API_BASE_URL=...`).
  /// Empty means the app runs on demo data, unless [webIap] is on.
  static const String mtApiBaseUrl = String.fromEnvironment('MT_API_BASE_URL');

  /// `--dart-define MT_DEMO=true` runs without Firebase and signed in as a demo
  /// member: for screenshots and reviews of the design.
  static const bool demoMode = bool.fromEnvironment('MT_DEMO');

  /// `--dart-define MT_WEB_IAP=true`: the production web build served at
  /// app.multitecua.com behind Google IAP. IAP has already signed the member
  /// in, so there is no Firebase and no sign-in screen; the API is the same
  /// origin (`/api`) and the server knows who calls from the IAP token.
  static const bool webIap = bool.fromEnvironment('MT_WEB_IAP');

  static bool get hasMtApi => webIap || mtApiBaseUrl.isNotEmpty;

  /// Where the member API lives. Same origin in [webIap] mode.
  static String get apiBaseUrl =>
      webIap ? '${Uri.base.origin}/api' : mtApiBaseUrl;

  /// IAP's own path that forgets the Google account in this browser.
  static const String iapSignOutPath = '/_gcp_iap/clear_login_cookie';
}
