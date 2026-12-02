// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/json_readers.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/invoice.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

part 'membership_dto.freezed.dart';
part 'membership_dto.g.dart';

/// `GET /v1/membership`
/// `{label, next_charge, cancel_at_period_end, renewal_due, started_at?,
/// amount_cents?, currency?, last_payment?, invoices?, application?}`.
/// `application` is `paid_pending_approval` while the board decides.
@Freezed(toJson: false)
abstract class MembershipDto with _$MembershipDto {
  const factory MembershipDto({
    @JsonKey(name: 'next_charge', fromJson: readDate) DateTime? nextCharge,
    @JsonKey(name: 'cancel_at_period_end')
    @Default(false)
    bool cancelAtPeriodEnd,
    @JsonKey(name: 'renewal_due') @Default(false) bool renewalDue,
    @JsonKey(name: 'started_at', fromJson: readDate) DateTime? startedAt,
    @JsonKey(name: 'amount_cents') @Default(1200) int amountCents,
    @Default('EUR') String currency,
    @JsonKey(name: 'last_payment', fromJson: _parseLastPayment)
    InvoiceDto? lastPayment,
    @JsonKey(fromJson: _parseInvoices)
    @Default(<InvoiceDto>[])
    List<InvoiceDto> invoices,
    String? application,
    @JsonKey(name: 'payment_failed', readValue: _readPaymentFailed)
    @Default(false)
    bool paymentFailed,
    @JsonKey(name: 'grace_until', fromJson: readDate) DateTime? graceUntil,
    @JsonKey(name: 'hours_left') int? hoursLeft,
    @JsonKey(name: 'invoices_unavailable', readValue: _readInvoicesUnavailable)
    @Default(false)
    bool invoicesUnavailable,
  }) = _MembershipDto;

  const MembershipDto._();

  factory MembershipDto.fromJson(Map<String, dynamic> json) =>
      _$MembershipDtoFromJson(json);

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
    final invoices = this.invoices.map((i) => i.toDomain()).toList();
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
      lastPayment:
          lastPayment?.toDomain() ?? (invoices.isEmpty ? null : invoices.first),
      invoices: invoices,
      invoicesUnavailable: invoicesUnavailable,
    );
  }
}

/// `GET /v1/membership/application` `{state}`: what a visitor's paid
/// application became.
@Freezed(toJson: false)
abstract class MembershipApplicationDto with _$MembershipApplicationDto {
  const factory MembershipApplicationDto({String? state}) =
      _MembershipApplicationDto;

  const MembershipApplicationDto._();

  factory MembershipApplicationDto.fromJson(Map<String, dynamic> json) =>
      _$MembershipApplicationDtoFromJson(json);

  /// A visitor's membership: only the application, nothing paid.
  MembershipDto toMembership() => MembershipDto(application: state);
}

/// One receipt: `{id, issued_at, amount_cents, currency, paid, pdf_url}`.
@Freezed(toJson: false)
abstract class InvoiceDto with _$InvoiceDto {
  const factory InvoiceDto({
    @Default('') String id,
    @JsonKey(name: 'issued_at', fromJson: readDate) DateTime? issuedAt,
    @JsonKey(name: 'amount_cents') @Default(0) int amountCents,
    @Default('EUR') String currency,
    @Default(true) bool paid,
    @JsonKey(name: 'pdf_url', fromJson: readString) String? pdfUrl,
  }) = _InvoiceDto;

  const InvoiceDto._();

  factory InvoiceDto.fromJson(Map<String, dynamic> json) =>
      _$InvoiceDtoFromJson(json);

  Invoice toDomain() => Invoice(
    id: id,
    issuedAt: issuedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
    amountCents: amountCents,
    currency: currency,
    paid: paid,
    pdfUrl: pdfUrl == null ? null : Uri.tryParse(pdfUrl!),
  );
}

InvoiceDto? _parseLastPayment(Object? raw) =>
    raw is Map<String, dynamic> ? InvoiceDto.fromJson(raw) : null;

List<InvoiceDto> _parseInvoices(Object? raw) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(InvoiceDto.fromJson)
        .toList();

Object? _readPaymentFailed(Map<dynamic, dynamic> json, String key) =>
    json[key] as bool? ?? json['state'] == 'past_due';

Object? _readInvoicesUnavailable(Map<dynamic, dynamic> json, String key) =>
    json[key] == true || json['payments_unavailable'] == true;
