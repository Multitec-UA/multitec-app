import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_tier_option.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// What the member pays: the first account's ladder, or for another
/// account the new total and the three things to know before paying.
List<Widget> claudeChooseLadder(
  BuildContext context,
  ClaudeAccounts c,
  ClaudeTier tier,
  ClaudeFirstCharge first,
  int price,
  ClaudeWorkspace ws, {
  required bool adding,
  double top = 32,
}) {
  final l10n = context.l10n;
  final lastDay = first.anchor.subtract(const Duration(days: 1));
  final from = first.anchor.subtract(Duration(days: first.days));
  final range = (context.dayMonth(from), context.dayMonth(lastDay));
  final day = '${ws.chargeDay ?? first.anchor.day}';
  final today = first.freeStart
      ? l10n.clFreeUntil(context.dayMonth(lastDay))
      : context.money(first.amountCents);
  if (!adding) {
    return [
      MtSectionTitle(l10n.clWhatYouPay, top: top),
      MtBox(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            MtLadderRow(
              label: l10n.clTodayRange(range.$1, range.$2),
              value: today,
              big: true,
              wordValue: first.freeStart,
            ),
            MtLadderRow(
              label: l10n.clAfterEvery(day, ws.name),
              value: context.money(price),
            ),
            MtLadderRow(
              label: l10n.clCancelRow,
              value: l10n.clCancelAnytime,
              wordValue: true,
              last: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (c.capacityFree != null)
        Text(
          l10n.clSetupNote('${c.capacityFree}'),
          style: TextStyle(
            fontSize: MtFontSize.sm,
            color: context.mtColors.textDim,
          ),
        ),
    ];
  }
  final now = c.monthTotalCents;
  final days = c.charging.map((a) => a.workspace.chargeDay).toSet();
  return [
    MtSectionTitle(l10n.clYourTotal, top: top),
    MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          MtLadderRow(
            label: days.length == 1 && days.first != null
                ? l10n.clNowOnDay('${days.first}')
                : l10n.clNowTotal,
            value: context.money(now),
          ),
          MtLadderRow(
            label: l10n.clWithNew,
            value: context.money(now + price),
            big: true,
          ),
          MtLadderRow(
            label: l10n.clTodayOnlyNew(range.$1, range.$2),
            value: today,
            wordValue: first.freeStart,
          ),
          MtLadderRow(
            label: l10n.clAfterNew(day),
            value: context.money(price),
            last: true,
          ),
        ],
      ),
    ),
    MtSectionTitle(l10n.clBefore),
    MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          MtListRow(
            leading: const MtHexIcon(Icons.mail),
            title: l10n.clB1Title,
            subtitle: l10n.clB1Sub,
            trail: MtRowTrail.none,
          ),
          MtListRow(
            leading: const MtHexIcon(Icons.warning_rounded),
            title: l10n.clB2Title,
            subtitle: l10n.clB2Sub,
            trail: MtRowTrail.none,
          ),
          MtListRow(
            leading: const MtHexIcon(Icons.swap_horiz),
            title: l10n.clB3Title,
            subtitle: l10n.clB3Sub,
            trail: MtRowTrail.none,
            last: true,
          ),
        ],
      ),
    ),
  ];
}
