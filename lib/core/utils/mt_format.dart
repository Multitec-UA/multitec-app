import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Dates and amounts the way the mockups write them: "24 jun 2027" and
/// "12,00 €" with a non-breaking space so the symbol never wraps alone.
abstract final class MtFormat {
  static String money(BuildContext context, int cents, [String? currency]) {
    final locale = Localizations.localeOf(context).languageCode;
    final text = NumberFormat.currency(
      locale: locale,
      symbol: _symbol(currency),
    ).format(cents / 100);
    return _nbsp(text);
  }

  /// Whole euros without decimals ("12 €") for prices that are always round.
  static String moneyShort(BuildContext context, int cents, [String? c]) {
    final locale = Localizations.localeOf(context).languageCode;
    final text = NumberFormat.currency(
      locale: locale,
      symbol: _symbol(c),
      decimalDigits: cents % 100 == 0 ? 0 : 2,
    ).format(cents / 100);
    return _nbsp(text);
  }

  static String date(BuildContext context, DateTime d) => _nbsp(
    DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(d),
  );

  static String dayMonth(BuildContext context, DateTime d) => _nbsp(
    DateFormat.MMMd(Localizations.localeOf(context).languageCode).format(d),
  );

  static String monthShort(BuildContext context, DateTime d) =>
      DateFormat.MMM(Localizations.localeOf(context).languageCode).format(d);

  /// "sáb", "sat".
  static String weekdayShort(BuildContext context, DateTime d) => DateFormat.E(
    Localizations.localeOf(context).languageCode,
  ).format(d).replaceAll('.', '');

  static String monthYear(BuildContext context, DateTime d) =>
      DateFormat.yMMM(Localizations.localeOf(context).languageCode).format(d);

  static String _symbol(String? currency) =>
      (currency ?? 'EUR') == 'EUR' ? '€' : currency!;

  static String _nbsp(String s) => s.replaceAll(' ', ' ');
}

/// "1.329" in Spanish, "1,329" in English.
abstract final class MtFormatNumbers {
  static String grouped(Locale locale, int n) {
    final sep = locale.languageCode == 'es' ? '.' : ',';
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(sep);
      b.write(s[i]);
    }
    return b.toString();
  }
}
