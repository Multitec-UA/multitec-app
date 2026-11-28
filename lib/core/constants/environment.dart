class Environment {
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const String googleMapsUrl = String.fromEnvironment('GOOGLE_MAPS_URL');
  static const String multitecUrl = String.fromEnvironment('MULTITEC_URL');
  static const String square1Url = String.fromEnvironment('SQUARE1_URL');

  /// Base URL of the planned mt-app-api (`--dart-define MT_API_BASE_URL=...`).
  /// Empty means the app runs on demo data.
  static const String mtApiBaseUrl = String.fromEnvironment('MT_API_BASE_URL');
  /// `--dart-define MT_DEMO=true` runs without Firebase and signed in as a demo
  /// member: for screenshots and reviews of the design.
  static const bool demoMode = bool.fromEnvironment('MT_DEMO');
  static bool get hasMtApi => mtApiBaseUrl.isNotEmpty;
}
