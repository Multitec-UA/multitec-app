// A port: core/network names it and the auth feature fills it, so the API
// client never imports a feature.
// ignore_for_file: one_member_abstracts

/// Where the member API client gets the ID token it sends.
abstract class TokenSource {
  /// A valid ID token, or null when signed out. [forceRefresh] skips any
  /// cached token (after the server answered 401).
  Future<String?> freshToken({bool forceRefresh = false});
}
