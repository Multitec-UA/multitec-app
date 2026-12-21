// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claude_accounts_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClaudeAccountsDto _$ClaudeAccountsDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeAccountsDto(
      seats: json['seats'] == null
          ? const <ClaudeSeatDto>[]
          : _parseSeats(json['seats']),
      monthTotalCents: readInt(json['month_total_cents']),
      upcoming: json['upcoming'] == null
          ? const <ClaudeUpcomingDto>[]
          : _parseUpcoming(json['upcoming']),
      tiers: json['tiers'] == null
          ? const <String, ClaudeTierOfferDto>{}
          : _parseTiers(json['tiers']),
      canAdd: readTrueAt(json, 'can_add') as bool? ?? false,
      addBlocked: _parseBlocked(json['add_blocked']),
      addFreesOn: readDay(json['add_frees_on']),
      nextWorkspace: _parseWorkspace(json['next_workspace']),
      firstCharge: json['first_charge'] == null
          ? const <String, ClaudeFirstChargeDto>{}
          : _parseFirstCharges(json['first_charge']),
      capacity: _parseCapacity(json['capacity']),
    );

_ClaudeSeatDto _$ClaudeSeatDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeSeatDto(
      id: readString(json['id']),
      tier: readString(json['tier']),
      state: readString(json['state']),
      workspace: _parseWorkspace(json['workspace']),
      priceCents: readInt(json['price_cents']),
      currency: json['currency'] as String?,
      nextCharge: _parseNextCharge(json['next_charge']),
      accessUntil: readDay(json['access_until']),
      paymentFailedAt: readDay(json['payment_failed_at']),
      amountDueCents: readInt(json['amount_due_cents']),
      card: _parseCard(json['card']),
      canCancel: readTrueAt(json, 'can_cancel') as bool? ?? false,
      canResume: readTrueAt(json, 'can_resume') as bool? ?? false,
    );

_ClaudeWorkspaceDto _$ClaudeWorkspaceDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeWorkspaceDto(
      key: readString(json['key']),
      name: readString(json['name']),
      chargeDay: readInt(json['charge_day']),
    );

_ClaudeNextChargeDto _$ClaudeNextChargeDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeNextChargeDto(
      date: readDay(json['date']),
      amountCents: readInt(json['amount_cents']),
    );

_ClaudeCardDto _$ClaudeCardDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeCardDto(
      brand: json['brand'] as String?,
      last4: json['last4'] as String?,
    );

_ClaudeUpcomingDto _$ClaudeUpcomingDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeUpcomingDto(
      seatId: readString(json['seat_id']),
      date: readDay(json['date']),
      amountCents: readInt(json['amount_cents']),
      due: readTrueAt(json, 'due') as bool? ?? false,
    );

_ClaudeTierOfferDto _$ClaudeTierOfferDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeTierOfferDto(
      priceCents: readInt(json['price_cents']),
      usage: _parseText(json['usage']),
      listPriceCents: readInt(json['list_price_cents']),
      available: readTrueAt(json, 'available') as bool? ?? false,
    );

_ClaudeFirstChargeDto _$ClaudeFirstChargeDtoFromJson(
  Map<String, dynamic> json,
) => _ClaudeFirstChargeDto(
  amountCents: readInt(json['amount_cents']),
  days: readInt(json['days']),
  anchor: readDay(json['anchor']),
  freeStart: readTrueAt(json, 'free_start') as bool? ?? false,
);

_ClaudeCapacityDto _$ClaudeCapacityDtoFromJson(Map<String, dynamic> json) =>
    _ClaudeCapacityDto(
      free: readInt(json['free']),
      total: readInt(json['total']),
    );
