import 'package:multitec_app/features/subscriptions/data/demo/demo_query.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// The Claude account states of the v2 mockups, for the demo build and the
/// tests. Pick one with `?claude=<name>` in the demo web build.
enum DemoClaude {
  none,
  standard,
  premium,
  two,
  twoPremium,
  oneEnds,
  failed,
  requested,
  full;

  static DemoClaude? fromName(String? name) =>
      DemoClaude.values.where((v) => v.name == name).firstOrNull;

  /// The one `?claude=<name>` asks for in the demo web build.
  static DemoClaude? fromQuery() => fromName(demoQuery('claude'));
}

/// Builds the member's Claude accounts the way `GET /v1/claude/seats`
/// answers them, relative to the given day:
/// MultitecUA charges on the 28th, Multitecua-Teams on the 26th.
class DemoClaudeAccounts {
  DemoClaudeAccounts(this.kind);

  DemoClaude kind;

  /// Accounts the member cancelled or resumed in this session.
  final Map<String, bool> _cancelled = {};

  static const main = ClaudeWorkspaceDto(
    key: 'main',
    name: 'MultitecUA',
    chargeDay: 28,
  );
  static const second = ClaudeWorkspaceDto(
    key: 'second',
    name: 'Multitecua-Teams',
    chargeDay: 26,
  );
  static const premiumCents = 4500;
  static const standardCents = 1000;

  static const _active = 'active';
  static const _pastDue = 'past_due';
  static const _cancelling = 'cancelling';
  static const _requested = 'requested';

  void setCancelled(String id, {required bool value}) => _cancelled[id] = value;

  static DateTime nextDay(DateTime today, int day) {
    final t = DateTime(today.year, today.month, today.day);
    final thisMonth = DateTime(t.year, t.month, day);
    return thisMonth.isAfter(t)
        ? thisMonth
        : DateTime(t.year, t.month + 1, day);
  }

  /// claude-seats `pricing.first_charge_plan`: the days from today to the day
  /// before the anchor, prorated over the anchor's month length, rounded.
  static ClaudeFirstChargeDto firstCharge(
    int monthly,
    DateTime today,
    int day,
  ) {
    final t = DateTime(today.year, today.month, today.day);
    final anchor = nextDay(t, day);
    final prev = DateTime(anchor.year, anchor.month - 1, day);
    final cycle = anchor.difference(prev).inDays;
    final days = anchor.difference(t).inDays;
    final amount = (monthly * days / cycle).round();
    return ClaudeFirstChargeDto(
      amountCents: amount < 50 ? 0 : amount,
      days: days,
      anchor: anchor,
      freeStart: amount < 50,
    );
  }

  ClaudeSeatDto _seat(
    String id,
    ClaudeTier tier,
    ClaudeWorkspaceDto ws,
    DateTime today, {
    String state = _active,
  }) {
    final cents = tier == ClaudeTier.premium ? premiumCents : standardCents;
    final next = nextDay(today, ws.chargeDay!);
    final cancelled = _cancelled[id] ?? state == _cancelling;
    final s = cancelled ? _cancelling : state;
    return ClaudeSeatDto(
      id: id,
      tier: claudeTierKey(tier),
      state: s,
      workspace: ws,
      priceCents: cents,
      nextCharge: s == _cancelling
          ? null
          : ClaudeNextChargeDto(date: next, amountCents: cents),
      accessUntil: s == _cancelling
          ? next.subtract(const Duration(days: 1))
          : null,
      paymentFailedAt: s == _pastDue
          ? DateTime(today.year, today.month, ws.chargeDay!)
          : null,
      amountDueCents: s == _pastDue ? cents : null,
      card: const ClaudeCardDto(brand: 'visa', last4: '4242'),
      canCancel: s != _cancelling,
      canResume: s == _cancelling,
    );
  }

  ClaudeAccountsDto build(DateTime today) {
    const p = ClaudeTier.premium;
    const e = ClaudeTier.standard;
    final seats = switch (kind) {
      DemoClaude.none || DemoClaude.full => <ClaudeSeatDto>[],
      DemoClaude.standard => [_seat('sub_demoE2', e, second, today)],
      DemoClaude.premium => [_seat('sub_demoP1', p, main, today)],
      DemoClaude.two => [
        _seat('sub_demoP1', p, main, today),
        _seat('sub_demoE2', e, second, today),
      ],
      DemoClaude.twoPremium => [
        _seat('sub_demoP1', p, main, today),
        _seat('sub_demoP2', p, second, today),
      ],
      DemoClaude.oneEnds => [
        _seat('sub_demoP1', p, main, today),
        _seat('sub_demoE2', e, second, today, state: _cancelling),
      ],
      DemoClaude.failed => [
        _seat('sub_demoP1', p, main, today),
        _seat('sub_demoE2', e, second, today, state: _pastDue),
      ],
      DemoClaude.requested => [
        _seat('sub_demoP1', p, main, today, state: _requested),
      ],
    };
    final charging = seats.where((s) => s.state != _cancelling).toList();
    final upcoming = <ClaudeUpcomingDto>[
      for (final s in seats.where((s) => s.state == _pastDue))
        ClaudeUpcomingDto(
          seatId: s.id,
          date: s.paymentFailedAt,
          amountCents: s.amountDueCents,
          due: true,
        ),
      ...(charging
          .map(
            (s) => ClaudeUpcomingDto(
              seatId: s.id,
              date: s.nextCharge!.date,
              amountCents: s.priceCents,
            ),
          )
          .toList()
        ..sort((x, y) => x.date!.compareTo(y.date!))),
    ];
    final taken = seats.map((s) => s.workspace!.key).toSet();
    final target = [main, second].where((w) => !taken.contains(w.key));
    final next = target.firstOrNull;
    final full = kind == DemoClaude.full;
    final freesOn = seats
        .where((s) => s.state == _cancelling)
        .map((s) => s.accessUntil!)
        .firstOrNull;
    return ClaudeAccountsDto(
      seats: seats,
      monthTotalCents: charging.fold<int>(0, (sum, s) => sum + s.priceCents!),
      upcoming: upcoming,
      tiers: const {
        'standard': ClaudeTierOfferDto(
          priceCents: standardCents,
          usage: '1.25',
          available: true,
        ),
        'premium': ClaudeTierOfferDto(
          priceCents: premiumCents,
          usage: '6.25',
          listPriceCents: 9000,
          available: true,
        ),
      },
      canAdd: next != null && !full,
      addBlocked: full
          ? 'programme_full'
          : next == null
          ? 'all_workspaces_taken'
          : null,
      addFreesOn: next == null ? freesOn : null,
      nextWorkspace: next,
      firstCharge: next == null
          ? const {}
          : {
              claudeTierKey(e): firstCharge(
                standardCents,
                today,
                next.chargeDay!,
              ),
              claudeTierKey(p): firstCharge(
                premiumCents,
                today,
                next.chargeDay!,
              ),
            },
      capacity: ClaudeCapacityDto(free: full ? 0 : 23, total: 150),
    );
  }
}
