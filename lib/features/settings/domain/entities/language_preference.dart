import 'package:freezed_annotation/freezed_annotation.dart' show immutable;

/// The language the member chose for the app (`en`, or `es` + `ES`).
@immutable
class LanguagePreference {
  const LanguagePreference(this.languageCode, [this.countryCode]);

  final String languageCode;
  final String? countryCode;

  @override
  bool operator ==(Object other) =>
      other is LanguagePreference &&
      other.languageCode == languageCode &&
      other.countryCode == countryCode;

  @override
  int get hashCode => Object.hash(languageCode, countryCode);

  @override
  String toString() => 'LanguagePreference($languageCode, $countryCode)';
}
