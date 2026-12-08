// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'membership_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MembershipDto _$MembershipDtoFromJson(
  Map<String, dynamic> json,
) => _MembershipDto(
  nextCharge: readDate(json['next_charge']),
  cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
  renewalDue: json['renewal_due'] as bool? ?? false,
  startedAt: readDate(json['started_at']),
  amountCents: (json['amount_cents'] as num?)?.toInt() ?? 1200,
  currency: json['currency'] as String? ?? 'EUR',
  lastPayment: _parseLastPayment(json['last_payment']),
  invoices: json['invoices'] == null
      ? const <InvoiceDto>[]
      : _parseInvoices(json['invoices']),
  application: json['application'] as String?,
  paymentFailed: _readPaymentFailed(json, 'payment_failed') as bool? ?? false,
  graceUntil: readDate(json['grace_until']),
  hoursLeft: (json['hours_left'] as num?)?.toInt(),
  invoicesUnavailable:
      _readInvoicesUnavailable(json, 'invoices_unavailable') as bool? ?? false,
);

_MembershipApplicationDto _$MembershipApplicationDtoFromJson(
  Map<String, dynamic> json,
) => _MembershipApplicationDto(state: json['state'] as String?);

_InvoiceDto _$InvoiceDtoFromJson(Map<String, dynamic> json) => _InvoiceDto(
  id: json['id'] as String? ?? '',
  issuedAt: readDate(json['issued_at']),
  amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
  currency: json['currency'] as String? ?? 'EUR',
  paid: json['paid'] as bool? ?? true,
  pdfUrl: readString(json['pdf_url']),
);
