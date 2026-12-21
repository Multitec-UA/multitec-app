import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/utils/clock.dart';

part 'renewal_quote.freezed.dart';

/// What a renewal will do, shown before the member pays.
@freezed
abstract class RenewalQuote with _$RenewalQuote {
  const factory RenewalQuote({
    required DateTime newPaidUntil,
    required int amountCents,
    required String currency,

    /// Days still running that the renewal keeps.
    required int daysKept,
    DateTime? currentPaidUntil,
  }) = _RenewalQuote;

  /// The new year starts where the old one ends, so paying early never loses
  /// days. If the year already ended it starts today.
  factory RenewalQuote.compute({
    required DateTime now,
    required int amountCents,
    required String currency,
    DateTime? paidUntil,
  }) {
    final running = paidUntil != null && paidUntil.daysSince(now) >= 0;
    final start = running ? paidUntil : now;
    return RenewalQuote(
      currentPaidUntil: paidUntil,
      newPaidUntil: start.plusOneYear().dateOnly,
      amountCents: amountCents,
      currency: currency,
      daysKept: running ? paidUntil.daysSince(now) : 0,
    );
  }
}
