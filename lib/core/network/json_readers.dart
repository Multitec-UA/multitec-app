/// Lenient readers for the mt-app-api payloads (used by the DTOs): a value of the wrong kind
/// reads as null instead of breaking the whole screen.
library;

/// A date (and time) when [raw] is a parseable string.
DateTime? readDate(Object? raw) =>
    raw is String ? DateTime.tryParse(raw) : null;

/// Only the calendar day (local midnight) of a parseable string.
DateTime? readDay(Object? raw) {
  final d = readDate(raw);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

/// A whole number when [raw] is any number.
int? readInt(Object? raw) => raw is num ? raw.toInt() : null;

/// A whole number when [raw] is any number, else 0.
int readIntOrZero(Object? raw) => readInt(raw) ?? 0;

/// An address when [raw] is a non-empty, parseable string.
Uri? readUri(Object? raw) =>
    raw is String && raw.isNotEmpty ? Uri.tryParse(raw) : null;

/// [raw] when it is a string.
String? readString(Object? raw) => raw is String ? raw : null;

/// True only for a JSON `true`.
bool readTrue(Object? raw) => raw == true;

/// [raw] as a JSON object, when it is one.
Map<String, dynamic>? readObject(Object? raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : null;

/// The JSON objects of a list; anything else is skipped.
Iterable<Map<String, dynamic>> readObjects(Object? raw) =>
    raw is List ? raw.whereType<Map<String, dynamic>>() : const [];

/// For `readValue`: true only for a JSON `true` under [key].
Object? readTrueAt(Map<dynamic, dynamic> json, String key) => json[key] == true;
