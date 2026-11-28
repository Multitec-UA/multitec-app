/// Injectable source of "now" so date logic is testable.
typedef Clock = DateTime Function();

/// Calendar helpers shared by the domain (no time-of-day, no DST surprises).
extension CalendarDateX on DateTime {
  /// Midnight of this date as a UTC value, so differences count whole days.
  DateTime get dateOnly => DateTime.utc(year, month, day);

  /// Whole calendar days from [other] to this date (negative if earlier).
  int daysSince(DateTime other) => dateOnly.difference(other.dateOnly).inDays;

  /// Same day next year; 29 Feb becomes 28 Feb.
  DateTime plusOneYear() {
    final isLeapDay = month == DateTime.february && day == 29;
    return DateTime(year + 1, month, isLeapDay ? 28 : day);
  }
}
