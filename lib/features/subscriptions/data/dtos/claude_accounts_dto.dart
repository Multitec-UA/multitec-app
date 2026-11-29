import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// Parses `GET /api/v1/claude/seats` (DESIGN-V2 "API contract"). Unknown
/// values never crash the screen: an unknown tier or state drops that row,
/// a missing amount stays null and the app shows no number.
abstract final class ClaudeAccountsDto {
  static ClaudeAccounts fromJson(Map<String, dynamic> json) {
    final accounts = <ClaudeAccount>[];
    for (final raw in _list(json['seats'])) {
      final a = _account(raw);
      if (a != null) accounts.add(a);
    }
    final tiers = <ClaudeTier, ClaudeTierOffer>{};
    final tiersRaw = json['tiers'];
    if (tiersRaw is Map) {
      for (final tier in ClaudeTier.values) {
        final t = tiersRaw[tierKey(tier)];
        if (t is! Map) continue;
        tiers[tier] = ClaudeTierOffer(
          tier: tier,
          priceCents: _int(t['price_cents']),
          usage: t['usage']?.toString(),
          listPriceCents: _int(t['list_price_cents']),
          available: t['available'] == true,
        );
      }
    }
    final first = <ClaudeTier, ClaudeFirstCharge>{};
    final firstRaw = json['first_charge'];
    if (firstRaw is Map) {
      for (final tier in ClaudeTier.values) {
        final f = firstRaw[tierKey(tier)];
        final anchor = f is Map ? _date(f['anchor']) : null;
        final amount = f is Map ? _int(f['amount_cents']) : null;
        if (f is! Map || anchor == null || amount == null) continue;
        first[tier] = ClaudeFirstCharge(
          amountCents: amount,
          days: _int(f['days']) ?? 0,
          anchor: anchor,
          freeStart: f['free_start'] == true,
        );
      }
    }
    final upcoming = <ClaudeUpcomingCharge>[];
    for (final u in _list(json['upcoming'])) {
      final date = _date(u['date']);
      final amount = _int(u['amount_cents']);
      final id = u['seat_id'];
      if (date == null || amount == null || id is! String) continue;
      upcoming.add(
        ClaudeUpcomingCharge(
          accountId: id,
          date: date,
          amountCents: amount,
          due: u['due'] == true,
        ),
      );
    }
    final capacity = json['capacity'];
    return ClaudeAccounts(
      accounts: accounts,
      monthTotalCents: _int(json['month_total_cents']) ?? 0,
      upcoming: upcoming,
      tiers: tiers,
      canAdd: json['can_add'] == true,
      addBlocked: _blocked(json['add_blocked']),
      addFreesOn: _date(json['add_frees_on']),
      nextWorkspace: _workspace(json['next_workspace']),
      firstCharge: first,
      capacityFree: capacity is Map ? _int(capacity['free']) : null,
      capacityTotal: capacity is Map ? _int(capacity['total']) : null,
    );
  }

  static String tierKey(ClaudeTier t) => switch (t) {
    ClaudeTier.standard => 'standard',
    ClaudeTier.premium => 'premium',
  };

  static ClaudeAccount? _account(Map<String, dynamic> j) {
    final id = j['id'];
    final tier = switch (j['tier']) {
      'standard' => ClaudeTier.standard,
      'premium' => ClaudeTier.premium,
      _ => null,
    };
    final state = switch (j['state']) {
      'requested' => ClaudeAccountState.requested,
      'active' => ClaudeAccountState.active,
      'past_due' => ClaudeAccountState.pastDue,
      'cancelling' => ClaudeAccountState.cancelling,
      _ => null,
    };
    final ws = _workspace(j['workspace']);
    if (id is! String || tier == null || state == null || ws == null) {
      return null;
    }
    final next = j['next_charge'];
    final card = j['card'];
    return ClaudeAccount(
      id: id,
      tier: tier,
      state: state,
      workspace: ws,
      priceCents: _int(j['price_cents']),
      currency: (j['currency'] as String?)?.toUpperCase() ?? 'EUR',
      nextChargeDate: next is Map ? _date(next['date']) : null,
      nextChargeCents: next is Map ? _int(next['amount_cents']) : null,
      accessUntil: _date(j['access_until']),
      paymentFailedAt: _date(j['payment_failed_at']),
      amountDueCents: _int(j['amount_due_cents']),
      cardBrand: card is Map ? card['brand'] as String? : null,
      cardLast4: card is Map ? card['last4'] as String? : null,
      canCancel: j['can_cancel'] == true,
      canResume: j['can_resume'] == true,
    );
  }

  static ClaudeWorkspace? _workspace(Object? raw) {
    if (raw is! Map) return null;
    final key = raw['key'];
    final name = raw['name'];
    if (key is! String || name is! String) return null;
    return ClaudeWorkspace(
      key: key,
      name: name,
      chargeDay: _int(raw['charge_day']),
    );
  }

  static ClaudeAddBlocked? _blocked(Object? raw) => switch (raw) {
    null => null,
    'all_workspaces_taken' => ClaudeAddBlocked.allWorkspacesTaken,
    'programme_full' => ClaudeAddBlocked.programmeFull,
    'no_workspace' => ClaudeAddBlocked.noWorkspace,
    'not_member' => ClaudeAddBlocked.notMember,
    _ => ClaudeAddBlocked.unknown,
  };

  static Iterable<Map<String, dynamic>> _list(Object? raw) =>
      raw is List ? raw.whereType<Map<String, dynamic>>() : const [];

  static int? _int(Object? raw) => raw is num ? raw.toInt() : null;

  static DateTime? _date(Object? raw) {
    if (raw is! String) return null;
    final d = DateTime.tryParse(raw);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }
}
