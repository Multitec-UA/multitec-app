import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// What the seat request screen may say about a tier's price. The monthly
/// price comes from Stripe through the server; the first, prorated charge is
/// computed by claude-seats (which owns the Checkout) and shown on its page,
/// so the app never puts an amount it did not get from that source on a
/// button.
class SeatOffer {
  const SeatOffer({
    required this.tier,
    this.monthlyCents,
    this.available = true,
  });

  factory SeatOffer.of(ClaudeSeat? seat, ClaudeTier tier) => SeatOffer(
    tier: tier,
    monthlyCents: seat?.tierPriceCents[tier],
    available: !(seat?.unavailableTiers.contains(tier) ?? false),
  );

  final ClaudeTier tier;

  /// Null when the price is not known.
  final int? monthlyCents;

  /// False: "Próximamente", it cannot be chosen.
  final bool available;
}
