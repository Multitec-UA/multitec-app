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
  }) = _ClaudeSeat;

  /// The seat is removed the day before the charge (ADR 0037), so a
  /// cancelling seat works until this day.
  static DateTime lastDay(DateTime charge) =>
      charge.subtract(const Duration(days: 1));

  /// Seats are charged on day 28 of every month. On day 28 itself the charge
  /// is today.
  static DateTime nextCharge(DateTime now) {
    final thisMonth = DateTime(now.year, now.month, 28);
    if (now.day <= 28) return thisMonth;
    return DateTime(now.year, now.month + 1, 28);
  }
}
