import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

part 'claude_seat.freezed.dart';

@freezed
abstract class ProgrammeCapacity with _$ProgrammeCapacity {
  const factory ProgrammeCapacity({required int free, required int total}) =
      _ProgrammeCapacity;

  const ProgrammeCapacity._();

  bool get isFull => free <= 0;
  int get taken => total - free;
}

/// The member's seat in the Claude Team programme.
@freezed
abstract class ClaudeSeat with _$ClaudeSeat {
  const factory ClaudeSeat({
    required ClaudeSeatState state,
    required ProgrammeCapacity capacity,
    required String currency,
    ClaudeTier? tier,
    int? monthlyPriceCents,
    DateTime? nextChargeAt,

    /// While cancelling: the last day the seat still works.
    DateTime? accessUntil,

    /// Last day to fix a failed payment; null when unknown (no date shown).
    DateTime? graceUntil,

    /// Monthly price of each tier as Stripe has it, in cents. A tier with no
    /// entry has no known price: the app shows no amount for it.
    @Default(<ClaudeTier, int>{}) Map<ClaudeTier, int> tierPriceCents,

    /// Tiers that cannot be asked for yet ("Próximamente").
    @Default(<ClaudeTier>{}) Set<ClaudeTier> unavailableTiers,
  }) = _ClaudeSeat;

  /// The seat is removed the day before the charge (ADR 0037), so a
  /// cancelling seat works until this day.
  static DateTime lastDay(DateTime charge) =>
      charge.subtract(const Duration(days: 1));

  /// The last day a seat works if it is cancelled now. A charge that is
  /// today or already past is the one being paid, so the seat runs until the
  /// day before the following charge.
  static DateTime endIfCancelled(DateTime now, DateTime? nextChargeAt) {
    var charge = nextChargeAt ?? nextCharge(now);
    final today = DateTime(now.year, now.month, now.day);
    final chargeDay = DateTime(charge.year, charge.month, charge.day);
    if (!chargeDay.isAfter(today)) {
      charge = DateTime(charge.year, charge.month + 1, 28);
    }
    return lastDay(charge);
  }

  /// Seats are charged on day 28 of every month. On day 28 itself the charge
  /// is today.
  static DateTime nextCharge(DateTime now) {
    final thisMonth = DateTime(now.year, now.month, 28);
    if (now.day <= 28) return thisMonth;
    return DateTime(now.year, now.month + 1, 28);
  }
}
