import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// `GET /v1/claude/seat`
/// `{status, tier, price_cents, currency, next_charge, access_until,
/// capacity: {free, total}, tiers: {standard: {price_cents, currency,
/// available}, premium: {...}}, prices: {standard, premium}}`. The prices come
/// from Stripe; null (or missing) means unknown.
class ClaudeSeatDto {
  const ClaudeSeatDto({
    required this.status,
    required this.free,
    required this.total,
    this.tier,
    this.priceCents,
    this.currency = 'EUR',
    this.nextCharge,
    this.accessUntil,
    this.graceUntil,
    this.tierPrices = const {},
    this.unavailable = const {},
  });

  factory ClaudeSeatDto.fromJson(Map<String, dynamic> json) {
    final capacity = json['capacity'];
    final cap = capacity is Map<String, dynamic>
        ? capacity
        : const <String, dynamic>{};
    return ClaudeSeatDto(
      status: json['status'] as String? ?? 'none',
      tier: json['tier'] as String?,
      priceCents: (json['price_cents'] as num?)?.toInt(),
      currency: json['currency'] as String? ?? 'EUR',
      nextCharge: _date(json['next_charge']),
      accessUntil: _date(json['access_until']),
      graceUntil: _date(json['grace_until']),
      free: (cap['free'] as num?)?.toInt() ?? 0,
      total: (cap['total'] as num?)?.toInt() ?? 0,
      tierPrices: _prices(json),
      unavailable: _unavailable(json),
    );
  }

  static ClaudeTier? _tier(Object? name) =>
      ClaudeTier.values.where((t) => t.name == name).firstOrNull;

  static Map<ClaudeTier, int> _prices(Map<String, dynamic> json) {
    final out = <ClaudeTier, int>{};
    final tiers = json['tiers'];
    if (tiers is Map) {
      for (final MapEntry(:key, :value) in tiers.entries) {
        final tier = _tier(key);
        final cents = value is Map ? value['price_cents'] : null;
        if (tier != null && cents is num) out[tier] = cents.toInt();
      }
    }
    final prices = json['prices'];
    if (prices is Map) {
      for (final MapEntry(:key, :value) in prices.entries) {
        final tier = _tier(key);
        if (tier != null && value is num) out.putIfAbsent(tier, value.toInt);
      }
    }
    return out;
  }

  static Set<ClaudeTier> _unavailable(Map<String, dynamic> json) {
    final tiers = json['tiers'];
    if (tiers is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in tiers.entries)
        if (_tier(key) != null && value is Map && value['available'] == false)
          _tier(key)!,
    };
  }

  final String status;
  final String? tier;
  final int? priceCents;
  final String currency;
  final DateTime? nextCharge;
  final DateTime? accessUntil;
  final DateTime? graceUntil;
  final int free;
  final int total;
  final Map<ClaudeTier, int> tierPrices;
  final Set<ClaudeTier> unavailable;

  ClaudeSeat toDomain() {
    final state = switch (status) {
      'requested' || 'pending' => ClaudeSeatState.requested,
      'active' => ClaudeSeatState.active,
      'past_due' || 'payment_failed' => ClaudeSeatState.paymentFailed,
      'cancelling' || 'cancel_at_period_end' => ClaudeSeatState.cancelling,
      'cancelled' || 'canceled' => ClaudeSeatState.cancelled,
      _ => ClaudeSeatState.none,
    };
    return ClaudeSeat(
      state: state,
      tier: switch (tier) {
        'premium' => ClaudeTier.premium,
        'standard' => ClaudeTier.standard,
        _ => null,
      },
      monthlyPriceCents: priceCents,
      currency: currency,
      capacity: ProgrammeCapacity(free: free, total: total),
      nextChargeAt: nextCharge,
      accessUntil: accessUntil,
      graceUntil: graceUntil,
      tierPriceCents: tierPrices,
      unavailableTiers: unavailable,
    );
  }
}

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
