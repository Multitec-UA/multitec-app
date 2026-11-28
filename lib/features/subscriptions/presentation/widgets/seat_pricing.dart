import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// Monthly price of each tier in cents. `null` means no price yet: the tier
/// cannot be chosen. Until the tiers endpoint exists (contract
/// `GET /v1/claude/tiers`) these are the figures of the mockups.
const Map<ClaudeTier, int?> kTierMonthlyCents = {
  ClaudeTier.standard: 4500,
  ClaudeTier.premium: null,
};

/// What a new seat costs today, for the price card.
class SeatQuote {
  const SeatQuote({
    required this.listCents,
    required this.monthlyCents,
    required this.firstChargeCents,
    required this.daysToCharge,
    required this.chargeDate,
  });

  factory SeatQuote.compute(DateTime now, int monthlyCents) {
    final charge = ClaudeSeat.nextCharge(now);
    final days = charge.daysSince(now);
    return SeatQuote(
      listCents: monthlyCents * 2,
      monthlyCents: monthlyCents,
      firstChargeCents: (monthlyCents * days / 30).round(),
      daysToCharge: days,
      chargeDate: charge,
    );
  }

  /// Public price of the same plan (Multitec members pay half).
  final int listCents;
  final int monthlyCents;

  /// Prorated first charge until the next day 28.
  final int firstChargeCents;
  final int daysToCharge;
  final DateTime chargeDate;
}
