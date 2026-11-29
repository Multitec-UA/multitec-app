import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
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
}

/// Builds the member's Claude accounts like the server would, relative to
/// the given day:
/// MultitecUA charges on the 28th, Multitecua-Teams on the 26th.
class DemoClaudeAccounts {
  DemoClaudeAccounts(this.kind);

  DemoClaude kind;

  /// Accounts the member cancelled or resumed in this session.
  final Map<String, bool> _cancelled = {};

  static const main = ClaudeWorkspace(
    key: 'main',
    name: 'MultitecUA',
    chargeDay: 28,
  );
  static const second = ClaudeWorkspace(
    key: 'second',
    name: 'Multitecua-Teams',
    chargeDay: 26,
  );
  static const premiumCents = 4500;
  static const standardCents = 1000;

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
  static ClaudeFirstCharge firstCharge(int monthly, DateTime today, int day) {
    final t = DateTime(today.year, today.month, today.day);
    final anchor = nextDay(t, day);
    final prev = DateTime(anchor.year, anchor.month - 1, day);
    final cycle = anchor.difference(prev).inDays;
    final days = anchor.difference(t).inDays;
    final amount = (monthly * days / cycle).round();
    return ClaudeFirstCharge(
      amountCents: amount < 50 ? 0 : amount,
      days: days,
      anchor: anchor,
      freeStart: amount < 50,
    );
  }

  ClaudeAccount _account(
    String id,
    ClaudeTier tier,
    ClaudeWorkspace ws,
    DateTime today, {
    ClaudeAccountState state = ClaudeAccountState.active,
  }) {
    final cents = tier == ClaudeTier.premium ? premiumCents : standardCents;
    final next = nextDay(today, ws.chargeDay!);
    final cancelled = _cancelled[id] ?? state == ClaudeAccountState.cancelling;
    final s = cancelled ? ClaudeAccountState.cancelling : state;
    return ClaudeAccount(
      id: id,
      tier: tier,
      state: s,
      workspace: ws,
      priceCents: cents,
      nextChargeDate: s == ClaudeAccountState.cancelling ? null : next,
      nextChargeCents: s == ClaudeAccountState.cancelling ? null : cents,
      accessUntil: s == ClaudeAccountState.cancelling
          ? next.subtract(const Duration(days: 1))
          : null,
      paymentFailedAt: s == ClaudeAccountState.pastDue
          ? DateTime(today.year, today.month, ws.chargeDay!)
          : null,
      amountDueCents: s == ClaudeAccountState.pastDue ? cents : null,
      cardBrand: 'visa',
      cardLast4: '4242',
      canCancel: s != ClaudeAccountState.cancelling,
      canResume: s == ClaudeAccountState.cancelling,
    );
  }

  ClaudeAccounts build(DateTime today) {
    const p = ClaudeTier.premium;
    const e = ClaudeTier.standard;
    final accounts = switch (kind) {
      DemoClaude.none || DemoClaude.full => <ClaudeAccount>[],
      DemoClaude.standard => [_account('sub_demoE2', e, second, today)],
      DemoClaude.premium => [_account('sub_demoP1', p, main, today)],
      DemoClaude.two => [
        _account('sub_demoP1', p, main, today),
        _account('sub_demoE2', e, second, today),
      ],
      DemoClaude.twoPremium => [
        _account('sub_demoP1', p, main, today),
        _account('sub_demoP2', p, second, today),
      ],
      DemoClaude.oneEnds => [
        _account('sub_demoP1', p, main, today),
        _account(
          'sub_demoE2',
          e,
          second,
          today,
          state: ClaudeAccountState.cancelling,
        ),
      ],
      DemoClaude.failed => [
        _account('sub_demoP1', p, main, today),
        _account(
          'sub_demoE2',
          e,
          second,
          today,
          state: ClaudeAccountState.pastDue,
        ),
      ],
      DemoClaude.requested => [
        _account(
          'sub_demoP1',
          p,
          main,
          today,
          state: ClaudeAccountState.requested,
        ),
      ],
    };
    final charging = accounts.where((a) => !a.isCancelling).toList();
    final upcoming = <ClaudeUpcomingCharge>[
      for (final a in accounts.where((a) => a.isPastDue))
        ClaudeUpcomingCharge(
          accountId: a.id,
          date: a.paymentFailedAt!,
          amountCents: a.amountDueCents!,
          due: true,
        ),
      ...(charging
          .map(
            (a) => ClaudeUpcomingCharge(
              accountId: a.id,
              date: a.nextChargeDate!,
              amountCents: a.priceCents!,
            ),
          )
          .toList()
        ..sort((x, y) => x.date.compareTo(y.date))),
    ];
    final taken = accounts.map((a) => a.workspace.key).toSet();
    final target = [main, second].where((w) => !taken.contains(w.key));
    final next = target.firstOrNull;
    final full = kind == DemoClaude.full;
    final freesOn = accounts
        .where((a) => a.isCancelling)
        .map((a) => a.accessUntil!)
        .firstOrNull;
    return ClaudeAccounts(
      accounts: accounts,
      monthTotalCents: charging.fold(0, (s, a) => s + a.priceCents!),
      upcoming: upcoming,
      tiers: const {
        e: ClaudeTierOffer(
          tier: e,
          priceCents: standardCents,
          usage: '1.25',
          available: true,
        ),
        p: ClaudeTierOffer(
          tier: p,
          priceCents: premiumCents,
          usage: '6.25',
          listPriceCents: 9000,
          available: true,
        ),
      },
      canAdd: next != null && !full,
      addBlocked: full
          ? ClaudeAddBlocked.programmeFull
          : next == null
          ? ClaudeAddBlocked.allWorkspacesTaken
          : null,
      addFreesOn: next == null ? freesOn : null,
      nextWorkspace: next,
      firstCharge: next == null
          ? const {}
          : {
              e: firstCharge(standardCents, today, next.chargeDay!),
              p: firstCharge(premiumCents, today, next.chargeDay!),
            },
      capacityFree: full ? 0 : 23,
      capacityTotal: 150,
    );
  }
}
