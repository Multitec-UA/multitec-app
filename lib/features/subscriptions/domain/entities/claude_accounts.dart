import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// The member's Claude accounts (S-6), from `GET /api/v1/claude/seats`.
///
/// A member can hold several accounts, one per espacio (Claude Team
/// workspace). Each account is charged on the day of its own espacio, so the
/// app never derives a date: it prints what the server sends.

enum ClaudeAccountState {
  /// Paid, the invitation is sent by hand in less than 24 h.
  requested,
  active,

  /// The last charge failed; Stripe retries.
  pastDue,

  /// Cancelled: no more charges, access until [ClaudeAccount.accessUntil].
  cancelling,
}

@immutable
class ClaudeWorkspace {
  const ClaudeWorkspace({
    required this.key,
    required this.name,
    required this.chargeDay,
  });

  final String key;

  /// "MultitecUA", "Multitecua-Teams".
  final String name;

  /// Day of the month this espacio bills on.
  final int? chargeDay;

  @override
  bool operator ==(Object other) =>
      other is ClaudeWorkspace &&
      other.key == key &&
      other.name == name &&
      other.chargeDay == chargeDay;

  @override
  int get hashCode => Object.hash(key, name, chargeDay);
}

@immutable
class ClaudeAccount {
  const ClaudeAccount({
    required this.id,
    required this.tier,
    required this.state,
    required this.workspace,
    this.priceCents,
    this.currency = 'EUR',
    this.nextChargeDate,
    this.nextChargeCents,
    this.accessUntil,
    this.paymentFailedAt,
    this.amountDueCents,
    this.cardBrand,
    this.cardLast4,
    this.canCancel = false,
    this.canResume = false,
  });

  /// Opaque id for the per-account actions.
  final String id;
  final ClaudeTier tier;
  final ClaudeAccountState state;
  final ClaudeWorkspace workspace;
  final int? priceCents;
  final String currency;
  final DateTime? nextChargeDate;
  final int? nextChargeCents;
  final DateTime? accessUntil;
  final DateTime? paymentFailedAt;
  final int? amountDueCents;
  final String? cardBrand;
  final String? cardLast4;
  final bool canCancel;
  final bool canResume;

  bool get isCancelling => state == ClaudeAccountState.cancelling;
  bool get isPastDue => state == ClaudeAccountState.pastDue;

  @override
  bool operator ==(Object other) =>
      other is ClaudeAccount &&
      other.id == id &&
      other.tier == tier &&
      other.state == state &&
      other.workspace == workspace &&
      other.priceCents == priceCents &&
      other.nextChargeDate == nextChargeDate &&
      other.accessUntil == accessUntil &&
      other.paymentFailedAt == paymentFailedAt &&
      other.canCancel == canCancel &&
      other.canResume == canResume;

  @override
  int get hashCode => Object.hash(
    id,
    tier,
    state,
    workspace,
    priceCents,
    nextChargeDate,
    accessUntil,
    paymentFailedAt,
    canCancel,
    canResume,
  );
}

/// One row of "Próximos cobros": one per account and date; a failed charge
/// still owed is [due] and comes first.
@immutable
class ClaudeUpcomingCharge {
  const ClaudeUpcomingCharge({
    required this.accountId,
    required this.date,
    required this.amountCents,
    this.due = false,
  });

  final String accountId;
  final DateTime date;
  final int amountCents;
  final bool due;
}

@immutable
class ClaudeTierOffer {
  const ClaudeTierOffer({
    required this.tier,
    this.priceCents,
    this.usage,
    this.listPriceCents,
    this.available = false,
  });

  final ClaudeTier tier;
  final int? priceCents;

  /// "1.25" / "6.25" times the use of Claude Pro per session.
  final String? usage;

  /// Premium only: what it would cost bought alone (90 €).
  final int? listPriceCents;
  final bool available;
}

/// What a new account pays today in [ClaudeAccounts.nextWorkspace].
@immutable
class ClaudeFirstCharge {
  const ClaudeFirstCharge({
    required this.amountCents,
    required this.days,
    required this.anchor,
    this.freeStart = false,
  });

  final int amountCents;
  final int days;

  /// The espacio's next charge day: the first period ends the day before.
  final DateTime anchor;
  final bool freeStart;
}

/// Why no account can be added now.
enum ClaudeAddBlocked {
  allWorkspacesTaken,
  programmeFull,
  noWorkspace,
  notMember,
  unknown,
}

@immutable
class ClaudeAccounts {
  const ClaudeAccounts({
    required this.accounts,
    this.monthTotalCents = 0,
    this.upcoming = const [],
    this.tiers = const {},
    this.canAdd = false,
    this.addBlocked,
    this.addFreesOn,
    this.nextWorkspace,
    this.firstCharge = const {},
    this.capacityFree,
    this.capacityTotal,
    this.currency = 'EUR',
  });

  final List<ClaudeAccount> accounts;
  final int monthTotalCents;
  final List<ClaudeUpcomingCharge> upcoming;
  final Map<ClaudeTier, ClaudeTierOffer> tiers;
  final bool canAdd;
  final ClaudeAddBlocked? addBlocked;

  /// When a cancelling account frees its espacio.
  final DateTime? addFreesOn;

  /// Where a new account would go.
  final ClaudeWorkspace? nextWorkspace;
  final Map<ClaudeTier, ClaudeFirstCharge> firstCharge;
  final int? capacityFree;
  final int? capacityTotal;
  final String currency;

  bool get isEmpty => accounts.isEmpty;
  int get count => accounts.length;

  List<ClaudeAccount> get charging =>
      accounts.where((a) => !a.isCancelling).toList();
  List<ClaudeAccount> get cancelling =>
      accounts.where((a) => a.isCancelling).toList();
  ClaudeAccount? get pastDue => accounts.where((a) => a.isPastDue).firstOrNull;
  bool get hasStandard => accounts.any((a) => a.tier == ClaudeTier.standard);

  ClaudeAccount? byId(String id) =>
      accounts.where((a) => a.id == id).firstOrNull;

  /// The earliest regular charge (not a debt).
  ClaudeUpcomingCharge? get nextCharge =>
      upcoming.where((u) => !u.due).firstOrNull;
}
