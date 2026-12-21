import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_seat_rows.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// "Próximos cobros": one row per Claude account and date (a failed charge
/// first, in red) and the fee's renewal; sorted by date.
class PlanesUpcomingCharges extends StatelessWidget {
  const PlanesUpcomingCharges({
    required this.claude,
    required this.membership,
    required this.now,
    this.first = false,
    super.key,
  });

  final ClaudeAccounts? claude;
  final MembershipSubscription membership;
  final DateTime now;

  /// First section of a desktop column: no space above its title.
  final bool first;

  /// Whether there is any charge to show.
  static bool hasRows(ClaudeAccounts? claude, MembershipSubscription m) {
    final c = claude;
    if (c != null && c.upcoming.any((u) => c.byId(u.accountId) != null)) {
      return true;
    }
    return m.autoRenew &&
        m.paidUntil != null &&
        m.state == MembershipState.active;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows =
        <
          ({
            DateTime date,
            Widget Function({required bool last}) build,
            bool due,
          })
        >[];
    final c = claude;
    if (c != null) {
      for (final u in c.upcoming) {
        final a = c.byId(u.accountId);
        if (a == null) continue;
        rows.add((
          date: u.date,
          due: u.due,
          build: ({required last}) => MtChargeRow(
            date: u.date,
            due: u.due,
            last: last,
            title: u.due
                ? l10n.plChargeDue(context.tierWord(a.tier))
                : context.tierName(a.tier),
            subtitle: u.due
                ? l10n.plChargeDueSub
                : a.workspace.chargeDay == null
                ? a.workspace.name
                : l10n.plChargeThen(
                    a.workspace.name,
                    '${a.workspace.chargeDay}',
                  ),
            amountCents: u.amountCents,
          ),
        ));
      }
    }
    final until = membership.paidUntil;
    if (membership.autoRenew &&
        until != null &&
        membership.state == MembershipState.active) {
      rows.add((
        date: until,
        due: false,
        build: ({required last}) => MtChargeRow(
          date: until,
          last: last,
          title: l10n.plFeeTitle,
          subtitle: l10n.plFeeRenewal('${until.year}'),
          amountCents: membership.amountCents,
        ),
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    rows.sort((a, b) {
      if (a.due != b.due) return a.due ? -1 : 1;
      return a.date.compareTo(b.date);
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MtSectionTitle(l10n.plUpcoming, top: first ? 0 : 32),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                rows[i].build(last: i == rows.length - 1),
            ],
          ),
        ),
      ],
    );
  }
}
