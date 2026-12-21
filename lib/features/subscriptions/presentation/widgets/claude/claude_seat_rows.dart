import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// Tier badge, hexagon 40x44: Premium filled `accent` with "P"; Estándar a
/// 3 px `accent` outline with "E".
class MtTierBadge extends StatelessWidget {
  const MtTierBadge(this.tier, {super.key});

  final ClaudeTier tier;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final premium = tier == ClaudeTier.premium;
    return Container(
      width: 40,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: MtHexagon(
          side: premium
              ? BorderSide.none
              : BorderSide(color: c.accent, width: 3),
        ),
        color: premium ? c.accent : null,
      ),
      child: Text(
        premium ? 'P' : 'E',
        style: TextStyle(
          fontSize: MtFontSize.base,
          fontWeight: FontWeight.w700,
          color: premium ? c.onAccent : c.accent,
        ),
      ),
    );
  }
}

/// One Claude account in a list (`MtSeatRow`): badge, full name, "espacio ·
/// its own date", status word and amount on the right. Hairline on top.
class MtSeatRow extends StatelessWidget {
  const MtSeatRow({required this.account, this.first = false, super.key});

  final ClaudeAccount account;

  /// No hairline above the first row of a card.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final a = account;
    final ws = a.workspace.name;
    final sub = switch (a.state) {
      ClaudeAccountState.requested => l10n.clRowSubRequested(ws),
      ClaudeAccountState.cancelling when a.accessUntil != null =>
        l10n.clRowSubEnds(ws, context.dayMonth(a.accessUntil!)),
      ClaudeAccountState.pastDue when a.paymentFailedAt != null =>
        l10n.clRowSubFailed(ws, context.dayMonth(a.paymentFailedAt!)),
      _ when a.nextChargeDate != null => l10n.clRowSub(
        ws,
        context.dayMonth(a.nextChargeDate!),
      ),
      _ => ws,
    };
    final status = switch (a.state) {
      ClaudeAccountState.requested => MtStatusWord(l10n.clStateRequested),
      ClaudeAccountState.active => MtStatusWord(l10n.clStateActive),
      ClaudeAccountState.pastDue => MtStatusWord(
        l10n.clStateFailed,
        kind: MtStatusKind.warn,
      ),
      ClaudeAccountState.cancelling => MtStatusWord(
        a.accessUntil == null
            ? l10n.clNoCharges
            : l10n.clStateEnds(context.dayMonth(a.accessUntil!)),
        kind: MtStatusKind.off,
      ),
    };
    final amount = a.isCancelling || a.priceCents == null
        ? Text(
            l10n.clNoCharges,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          )
        : Text(
            l10n.clPerMonthShort(context.moneyShort(a.priceCents!, a.currency)),
            style: mtMono(
              c.text,
              MtFontSize.sm,
              w: FontWeight.w500,
            ).copyWith(fontWeight: FontWeight.w700),
          );
    return Semantics(
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: first ? null : Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            MtTierBadge(a.tier),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tierName(a.tier),
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: a.isCancelling ? c.textDim : c.text,
                    ),
                  ),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      height: 1.35,
                      color: c.textDim,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [status, const SizedBox(height: 2), amount],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Total al mes": top border 2 `line`, label 13 / 700 uppercase, value in
/// Martian Mono 20 / 700, then a note.
class MtMonthTotal extends StatelessWidget {
  const MtMonthTotal({required this.cents, this.note, super.key});

  final int cents;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  context.l10n.clMonthTotal.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: c.text,
                  ),
                ),
              ),
              Text(context.money(cents), style: mtMono(c.text, MtFontSize.md)),
            ],
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note!,
              style: TextStyle(
                fontSize: MtFontSize.sm,
                height: 1.45,
                color: c.textDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One row of "Próximos cobros": date box, what, amount.
class MtChargeRow extends StatelessWidget {
  const MtChargeRow({
    required this.date,
    required this.title,
    required this.amountCents,
    this.subtitle,
    this.due = false,
    this.last = false,
    super.key,
  });

  final DateTime date;
  final String title;
  final String? subtitle;
  final int amountCents;
  final bool due;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final warn = due ? c.warnText : null;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                    color: warn ?? c.text,
                  ),
                ),
                Text(
                  MtFormat.monthShort(context, date).toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    height: 1.05,
                    color: warn ?? c.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: warn ?? c.text,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      height: 1.35,
                      color: warn ?? c.textDim,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            context.money(amountCents),
            style: mtMono(warn ?? c.text, MtFontSize.base),
          ),
        ],
      ),
    );
  }
}
