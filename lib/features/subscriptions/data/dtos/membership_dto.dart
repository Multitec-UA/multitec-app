import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/invoice.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

/// `GET /v1/membership`
/// `{label, next_charge, cancel_at_period_end, renewal_due, started_at?,
/// amount_cents?, currency?, last_payment?, invoices?, application?}`.
/// `application` is `paid_pending_approval` while the board decides.
class MembershipDto {
  const MembershipDto({
    this.nextCharge,
    this.cancelAtPeriodEnd = false,
    this.renewalDue = false,
    this.startedAt,
    this.amountCents = 1200,
    this.currency = 'EUR',
    this.lastPayment,
    this.invoices = const [],
    this.application,
    this.paymentFailed = false,
    this.graceUntil,
    this.hoursLeft,
    this.invoicesUnavailable = false,
  });

  factory MembershipDto.fromJson(Map<String, dynamic> json) {
    final invoices = (json['invoices'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_invoice)
        .toList();
    final last = json['last_payment'];
    return MembershipDto(
      nextCharge: _date(json['next_charge']),
      cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
      renewalDue: json['renewal_due'] as bool? ?? false,
      startedAt: _date(json['started_at']),
      amountCents: (json['amount_cents'] as num?)?.toInt() ?? 1200,
      currency: json['currency'] as String? ?? 'EUR',
      lastPayment: last is Map<String, dynamic> ? _invoice(last) : null,
      invoices: invoices,
      application: json['application'] as String?,
      paymentFailed:
          json['payment_failed'] as bool? ?? json['state'] == 'past_due',
      graceUntil: _date(json['grace_until']),
      hoursLeft: (json['hours_left'] as num?)?.toInt(),
      invoicesUnavailable:
          json['invoices_unavailable'] == true ||
          json['payments_unavailable'] == true,
    );
  }

  final DateTime? nextCharge;
  final bool cancelAtPeriodEnd;
  final bool renewalDue;
  final DateTime? startedAt;
  final int amountCents;
  final String currency;
  final Invoice? lastPayment;
  final List<Invoice> invoices;
  final String? application;
  final bool paymentFailed;
  final DateTime? graceUntil;
  final int? hoursLeft;
  final bool invoicesUnavailable;

  ApplicationOutcome? get _outcome => switch (application) {
    'paid_pending_approval' || 'pending' => ApplicationOutcome.pending,
    'approved' => ApplicationOutcome.approved,
    'rejected' => ApplicationOutcome.rejected,
    'refunded' => ApplicationOutcome.refunded,
    _ => null,
  };

  /// Combines `/v1/me` (paid-until, role) with this payload.
  MembershipSubscription toDomain({required MeDto me, required DateTime now}) {
    final autoRenew = !cancelAtPeriodEnd;
    final state = MembershipState.derive(
      now: now,
      isMember: me.role.isMember,
      autoRenew: autoRenew,
      paidUntil: me.memberUntil,
      pendingApproval: _outcome == ApplicationOutcome.pending,
      paymentFailed: paymentFailed,
    );
    return MembershipSubscription(
      state: state,
      amountCents: amountCents,
      currency: currency,
      autoRenew: autoRenew,
      paidUntil: me.memberUntil,
      startedAt: startedAt,
      nextChargeAt: autoRenew ? nextCharge : null,
      graceUntil: graceUntil,
      application: _outcome,
      applicationHoursLeft: hoursLeft,
      lastPayment: lastPayment ?? (invoices.isEmpty ? null : invoices.first),
      invoices: invoices,
      invoicesUnavailable: invoicesUnavailable,
    );
  }
}

Invoice _invoice(Map<String, dynamic> json) => Invoice(
  id: json['id'] as String? ?? '',
  issuedAt: _date(json['issued_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
  amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
  currency: json['currency'] as String? ?? 'EUR',
  paid: json['paid'] as bool? ?? true,
  pdfUrl: json['pdf_url'] is String
      ? Uri.tryParse(json['pdf_url'] as String)
      : null,
);

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
