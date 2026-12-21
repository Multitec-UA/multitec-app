import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_surface.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_seat_rows.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// No account yet: both tiers with their prices and one button.
class ClaudeSell extends StatelessWidget {
  const ClaudeSell({
    required this.claude,
    required this.nav,
    this.isMember = true,
    this.offline = false,
    this.compactHeader,
    super.key,
  });

  final ClaudeAccounts claude;
  final ClaudeNav nav;
  final bool isMember;
  final bool offline;

  /// Servicios draws its own header row instead of the kicker and title.
  final Widget? compactHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = claude;
    final full = c.addBlocked == ClaudeAddBlocked.programmeFull;
    final noWorkspace = c.addBlocked == ClaudeAddBlocked.noWorkspace;
    final header =
        compactHeader ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MtBandKicker(),
            MtBandTitle(
              full
                  ? l10n.clProgrammeFullTitle
                  : noWorkspace
                  ? l10n.clNoWorkspaceTitle
                  : l10n.clSellTitle,
            ),
          ],
        );
    if (full || noWorkspace) {
      final waitlist =
          nav.waitlist != null && context.serverAllows(ServerFeature.waitlist);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 8),
          // Promise a notice only when the waitlist exists (R2-6).
          ClaudeDimNote(
            !full
                ? l10n.clNoWorkspaceBody
                : waitlist
                ? l10n.clProgrammeFullBodyWaitlist('${c.capacityTotal ?? 150}')
                : l10n.clProgrammeFullBody('${c.capacityTotal ?? 150}'),
          ),
          if (full && waitlist) ...[
            const SizedBox(height: 12),
            MtBtn(
              label: l10n.clNotifyMe,
              onPressed: offline ? null : nav.waitlist,
              expand: true,
            ),
          ],
        ],
      );
    }
    final rows = <Widget>[
      for (final tier in const [ClaudeTier.standard, ClaudeTier.premium])
        _TierSellRow(tier: tier, offer: c.tiers[tier], first: false),
    ];
    final free = c.capacityFree;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 12),
        ...rows,
        const SizedBox(height: 12),
        if (isMember && context.serverAllows(ServerFeature.seatRequest))
          MtBtn(
            label: l10n.clChoose,
            onPressed: offline ? null : nav.choose,
            large: true,
            expand: true,
          )
        else if (!isMember) ...[
          ClaudeDimNote(l10n.clNotMemberNote),
          if (nav.join != null) ...[
            const SizedBox(height: 12),
            MtBtn(
              label: l10n.feeActJoin,
              onPressed: offline ? null : nav.join,
              large: true,
              expand: true,
            ),
          ],
        ],
        const SizedBox(height: 12),
        ClaudeDimNote(
          free == null ? l10n.clSellNoteNoCount : l10n.clSellNote('$free'),
        ),
      ],
    );
  }
}

class _TierSellRow extends StatelessWidget {
  const _TierSellRow({
    required this.tier,
    required this.offer,
    required this.first,
  });

  final ClaudeTier tier;
  final ClaudeTierOffer? offer;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final usage =
        offer?.usage?.replaceAll('.', ',') ??
        (tier == ClaudeTier.premium ? '6,25' : '1,25');
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          MtTierBadge(tier),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tierName(tier),
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                Text(
                  context.l10n.clUsage(usage),
                  style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                ),
              ],
            ),
          ),
          if (offer?.priceCents != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  context.moneyShort(offer!.priceCents!),
                  style: mtMono(c.text, MtFontSize.base),
                ),
                Text(
                  context.l10n.clPerMonth,
                  style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
