// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/json_readers.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

part 'claude_accounts_dto.freezed.dart';
part 'claude_accounts_dto.g.dart';

/// The wire name of a tier (`standard`, `premium`).
String claudeTierKey(ClaudeTier t) => switch (t) {
  ClaudeTier.standard => 'standard',
  ClaudeTier.premium => 'premium',
};

/// `GET /api/v1/claude/seats` (DESIGN-V2 "API contract"). Unknown values
/// never crash the screen: an unknown tier or state drops that row, a
/// missing amount stays null and the app shows no number.
@Freezed(toJson: false)
abstract class ClaudeAccountsDto with _$ClaudeAccountsDto {
  const factory ClaudeAccountsDto({
    @JsonKey(fromJson: _parseSeats)
    @Default(<ClaudeSeatDto>[])
    List<ClaudeSeatDto> seats,
    @JsonKey(name: 'month_total_cents', fromJson: readInt) int? monthTotalCents,
    @JsonKey(fromJson: _parseUpcoming)
    @Default(<ClaudeUpcomingDto>[])
    List<ClaudeUpcomingDto> upcoming,

    /// Keyed by the tier's wire name.
    @JsonKey(fromJson: _parseTiers)
    @Default(<String, ClaudeTierOfferDto>{})
    Map<String, ClaudeTierOfferDto> tiers,
    @JsonKey(name: 'can_add', readValue: readTrueAt)
    @Default(false)
    bool canAdd,
    @JsonKey(name: 'add_blocked', fromJson: _parseBlocked) String? addBlocked,
    @JsonKey(name: 'add_frees_on', fromJson: readDay) DateTime? addFreesOn,
    @JsonKey(name: 'next_workspace', fromJson: _parseWorkspace)
    ClaudeWorkspaceDto? nextWorkspace,

    /// Keyed by the tier's wire name.
    @JsonKey(name: 'first_charge', fromJson: _parseFirstCharges)
    @Default(<String, ClaudeFirstChargeDto>{})
    Map<String, ClaudeFirstChargeDto> firstCharge,
    @JsonKey(fromJson: _parseCapacity) ClaudeCapacityDto? capacity,
  }) = _ClaudeAccountsDto;

  const ClaudeAccountsDto._();

  factory ClaudeAccountsDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeAccountsDtoFromJson(json);

  ClaudeAccounts toDomain() {
    final tierOffers = <ClaudeTier, ClaudeTierOffer>{};
    final first = <ClaudeTier, ClaudeFirstCharge>{};
    for (final tier in ClaudeTier.values) {
      final offer = tiers[claudeTierKey(tier)];
      if (offer != null) tierOffers[tier] = offer.toDomain(tier);
      final charge = firstCharge[claudeTierKey(tier)]?.toDomain();
      if (charge != null) first[tier] = charge;
    }
    return ClaudeAccounts(
      accounts: seats.map((s) => s.toDomain()).nonNulls.toList(),
      monthTotalCents: monthTotalCents ?? 0,
      upcoming: upcoming.map((u) => u.toDomain()).nonNulls.toList(),
      tiers: tierOffers,
      canAdd: canAdd,
      addBlocked: switch (addBlocked) {
        null => null,
        'all_workspaces_taken' => ClaudeAddBlocked.allWorkspacesTaken,
        'programme_full' => ClaudeAddBlocked.programmeFull,
        'no_workspace' => ClaudeAddBlocked.noWorkspace,
        'not_member' => ClaudeAddBlocked.notMember,
        _ => ClaudeAddBlocked.unknown,
      },
      addFreesOn: addFreesOn,
      nextWorkspace: nextWorkspace?.toDomain(),
      firstCharge: first,
      capacityFree: capacity?.free,
      capacityTotal: capacity?.total,
    );
  }
}

/// One Claude account (`seats[]`).
@Freezed(toJson: false)
abstract class ClaudeSeatDto with _$ClaudeSeatDto {
  const factory ClaudeSeatDto({
    @JsonKey(fromJson: readString) String? id,
    @JsonKey(fromJson: readString) String? tier,
    @JsonKey(fromJson: readString) String? state,
    @JsonKey(fromJson: _parseWorkspace) ClaudeWorkspaceDto? workspace,
    @JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents,
    String? currency,
    @JsonKey(name: 'next_charge', fromJson: _parseNextCharge)
    ClaudeNextChargeDto? nextCharge,
    @JsonKey(name: 'access_until', fromJson: readDay) DateTime? accessUntil,
    @JsonKey(name: 'payment_failed_at', fromJson: readDay)
    DateTime? paymentFailedAt,
    @JsonKey(name: 'amount_due_cents', fromJson: readInt) int? amountDueCents,
    @JsonKey(fromJson: _parseCard) ClaudeCardDto? card,
    @JsonKey(name: 'can_cancel', readValue: readTrueAt)
    @Default(false)
    bool canCancel,
    @JsonKey(name: 'can_resume', readValue: readTrueAt)
    @Default(false)
    bool canResume,
  }) = _ClaudeSeatDto;

  const ClaudeSeatDto._();

  factory ClaudeSeatDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeSeatDtoFromJson(json);

  /// Null when the row has no id, workspace, or a tier or state this app
  /// does not know.
  ClaudeAccount? toDomain() {
    final id = this.id;
    final tier = switch (this.tier) {
      'standard' => ClaudeTier.standard,
      'premium' => ClaudeTier.premium,
      _ => null,
    };
    final state = switch (this.state) {
      'requested' => ClaudeAccountState.requested,
      'active' => ClaudeAccountState.active,
      'past_due' => ClaudeAccountState.pastDue,
      'cancelling' => ClaudeAccountState.cancelling,
      _ => null,
    };
    final ws = workspace?.toDomain();
    if (id == null || tier == null || state == null || ws == null) {
      return null;
    }
    return ClaudeAccount(
      id: id,
      tier: tier,
      state: state,
      workspace: ws,
      priceCents: priceCents,
      currency: currency?.toUpperCase() ?? 'EUR',
      nextChargeDate: nextCharge?.date,
      nextChargeCents: nextCharge?.amountCents,
      accessUntil: accessUntil,
      paymentFailedAt: paymentFailedAt,
      amountDueCents: amountDueCents,
      cardBrand: card?.brand,
      cardLast4: card?.last4,
      canCancel: canCancel,
      canResume: canResume,
    );
  }
}

/// `{key, name, charge_day}`.
@Freezed(toJson: false)
abstract class ClaudeWorkspaceDto with _$ClaudeWorkspaceDto {
  const factory ClaudeWorkspaceDto({
    @JsonKey(fromJson: readString) String? key,
    @JsonKey(fromJson: readString) String? name,
    @JsonKey(name: 'charge_day', fromJson: readInt) int? chargeDay,
  }) = _ClaudeWorkspaceDto;

  const ClaudeWorkspaceDto._();

  factory ClaudeWorkspaceDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeWorkspaceDtoFromJson(json);

  /// Null without a key or a name.
  ClaudeWorkspace? toDomain() {
    final key = this.key;
    final name = this.name;
    if (key == null || name == null) return null;
    return ClaudeWorkspace(key: key, name: name, chargeDay: chargeDay);
  }
}

/// A seat's `next_charge: {date, amount_cents}`.
@Freezed(toJson: false)
abstract class ClaudeNextChargeDto with _$ClaudeNextChargeDto {
  const factory ClaudeNextChargeDto({
    @JsonKey(fromJson: readDay) DateTime? date,
    @JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,
  }) = _ClaudeNextChargeDto;

  factory ClaudeNextChargeDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeNextChargeDtoFromJson(json);
}

/// A seat's `card: {brand, last4}`.
@Freezed(toJson: false)
abstract class ClaudeCardDto with _$ClaudeCardDto {
  const factory ClaudeCardDto({String? brand, String? last4}) = _ClaudeCardDto;

  factory ClaudeCardDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeCardDtoFromJson(json);
}

/// `upcoming[]`: `{seat_id, date, amount_cents, due}`.
@Freezed(toJson: false)
abstract class ClaudeUpcomingDto with _$ClaudeUpcomingDto {
  const factory ClaudeUpcomingDto({
    @JsonKey(name: 'seat_id', fromJson: readString) String? seatId,
    @JsonKey(fromJson: readDay) DateTime? date,
    @JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,
    @JsonKey(readValue: readTrueAt) @Default(false) bool due,
  }) = _ClaudeUpcomingDto;

  const ClaudeUpcomingDto._();

  factory ClaudeUpcomingDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeUpcomingDtoFromJson(json);

  /// Null without a seat, a date or an amount.
  ClaudeUpcomingCharge? toDomain() {
    final id = seatId;
    final date = this.date;
    final amount = amountCents;
    if (date == null || amount == null || id == null) return null;
    return ClaudeUpcomingCharge(
      accountId: id,
      date: date,
      amountCents: amount,
      due: due,
    );
  }
}

/// `tiers.<tier>`: `{price_cents, usage, list_price_cents, available}`.
@Freezed(toJson: false)
abstract class ClaudeTierOfferDto with _$ClaudeTierOfferDto {
  const factory ClaudeTierOfferDto({
    @JsonKey(name: 'price_cents', fromJson: readInt) int? priceCents,
    @JsonKey(fromJson: _parseText) String? usage,
    @JsonKey(name: 'list_price_cents', fromJson: readInt) int? listPriceCents,
    @JsonKey(readValue: readTrueAt) @Default(false) bool available,
  }) = _ClaudeTierOfferDto;

  const ClaudeTierOfferDto._();

  factory ClaudeTierOfferDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeTierOfferDtoFromJson(json);

  ClaudeTierOffer toDomain(ClaudeTier tier) => ClaudeTierOffer(
    tier: tier,
    priceCents: priceCents,
    usage: usage,
    listPriceCents: listPriceCents,
    available: available,
  );
}

/// `first_charge.<tier>`: `{amount_cents, days, anchor, free_start}`.
@Freezed(toJson: false)
abstract class ClaudeFirstChargeDto with _$ClaudeFirstChargeDto {
  const factory ClaudeFirstChargeDto({
    @JsonKey(name: 'amount_cents', fromJson: readInt) int? amountCents,
    @JsonKey(fromJson: readInt) int? days,
    @JsonKey(fromJson: readDay) DateTime? anchor,
    @JsonKey(name: 'free_start', readValue: readTrueAt)
    @Default(false)
    bool freeStart,
  }) = _ClaudeFirstChargeDto;

  const ClaudeFirstChargeDto._();

  factory ClaudeFirstChargeDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeFirstChargeDtoFromJson(json);

  /// Null without an anchor or an amount.
  ClaudeFirstCharge? toDomain() {
    final anchor = this.anchor;
    final amount = amountCents;
    if (anchor == null || amount == null) return null;
    return ClaudeFirstCharge(
      amountCents: amount,
      days: days ?? 0,
      anchor: anchor,
      freeStart: freeStart,
    );
  }
}

/// `capacity: {free, total}`.
@Freezed(toJson: false)
abstract class ClaudeCapacityDto with _$ClaudeCapacityDto {
  const factory ClaudeCapacityDto({
    @JsonKey(fromJson: readInt) int? free,
    @JsonKey(fromJson: readInt) int? total,
  }) = _ClaudeCapacityDto;

  factory ClaudeCapacityDto.fromJson(Map<String, dynamic> json) =>
      _$ClaudeCapacityDtoFromJson(json);
}

List<ClaudeSeatDto> _parseSeats(Object? raw) =>
    readObjects(raw).map(ClaudeSeatDto.fromJson).toList();

List<ClaudeUpcomingDto> _parseUpcoming(Object? raw) =>
    readObjects(raw).map(ClaudeUpcomingDto.fromJson).toList();

Map<String, ClaudeTierOfferDto> _parseTiers(Object? raw) => {
  if (raw is Map)
    for (final MapEntry(:key, :value) in raw.entries)
      if (key is String && value is Map)
        key: ClaudeTierOfferDto.fromJson(readObject(value)!),
};

Map<String, ClaudeFirstChargeDto> _parseFirstCharges(Object? raw) => {
  if (raw is Map)
    for (final MapEntry(:key, :value) in raw.entries)
      if (key is String && value is Map)
        key: ClaudeFirstChargeDto.fromJson(readObject(value)!),
};

ClaudeWorkspaceDto? _parseWorkspace(Object? raw) {
  final json = readObject(raw);
  return json == null ? null : ClaudeWorkspaceDto.fromJson(json);
}

ClaudeNextChargeDto? _parseNextCharge(Object? raw) {
  final json = readObject(raw);
  return json == null ? null : ClaudeNextChargeDto.fromJson(json);
}

ClaudeCardDto? _parseCard(Object? raw) {
  final json = readObject(raw);
  return json == null ? null : ClaudeCardDto.fromJson(json);
}

ClaudeCapacityDto? _parseCapacity(Object? raw) {
  final json = readObject(raw);
  return json == null ? null : ClaudeCapacityDto.fromJson(json);
}

/// Any value but null; one that is not a string reads as unknown.
String? _parseBlocked(Object? raw) => switch (raw) {
  null => null,
  final String s => s,
  _ => '',
};

String? _parseText(Object? raw) => raw?.toString();
