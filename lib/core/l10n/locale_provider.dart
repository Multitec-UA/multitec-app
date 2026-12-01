import 'dart:ui';

/// Read-only access to the app's active language for layers that must not
/// depend on the presentation layer (the network layer asks the server to
/// answer in it).
abstract class LocaleProvider {
  /// Language code (e.g. `es`) of the app's active locale.
  String get languageCode;
}

/// Shared source of truth for the active locale.
///
/// The presentation layer pushes the member's selection here on startup and
/// whenever it changes; the network layer reads it at request time. The app is
/// Spanish until the member picks a language, and so is this.
class AppLocaleProvider implements LocaleProvider {
  /// The app's language while the member has not picked one.
  static const Locale fallbackLocale = Locale('es');

  /// The explicitly selected locale, or `null` for [fallbackLocale].
  Locale? locale;

  @override
  String get languageCode => (locale ?? fallbackLocale).languageCode;
}
