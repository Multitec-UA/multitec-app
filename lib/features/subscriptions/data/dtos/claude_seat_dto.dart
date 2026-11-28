import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// `GET /v1/claude/seat`
/// `{status, tier, price_cents, currency, next_charge, access_until,
/// capacity: {free, total}}`.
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
    );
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
    );
  }
}

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
