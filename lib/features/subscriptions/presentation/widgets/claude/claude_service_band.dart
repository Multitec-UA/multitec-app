import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_surface.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_sell.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// The Servicios form of the band: Claude logo, a one-line summary, a status
/// word and the same buttons as Planes.
class ClaudeServiceBand extends StatelessWidget {
  const ClaudeServiceBand({
    required this.claude,
    required this.nav,
    this.isMember = true,
    this.failed = false,
    this.onRetry,
    super.key,
  });

  final ClaudeAccounts? claude;
  final ClaudeNav nav;
  final bool isMember;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = claude;
    return MtBandSurface(
      child: Builder(
        builder: (context) {
          final colors = context.mtColors;
          Widget head(String sub, [Widget? status]) => Row(
            children: [
              const MtHexIcon(Icons.auto_awesome, logo: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Claude',
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: MtFontSize.sm,
                        color: colors.textDim,
                      ),
                    ),
                    if (status != null) ...[const SizedBox(height: 4), status],
                  ],
                ),
              ),
            ],
          );
          if (c == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                head(failed ? l10n.errorCardTitle : l10n.clSellTitle),
                if (failed && onRetry != null) ...[
                  const SizedBox(height: 12),
                  MtBtn(
                    label: l10n.retry,
                    onPressed: onRetry,
                    kind: MtBtnKind.line,
                    expand: true,
                  ),
                ],
              ],
            );
          }
          if (c.isEmpty) {
            return ClaudeSell(
              claude: c,
              nav: nav,
              isMember: isMember,
              compactHeader: head(l10n.clSellTitle),
            );
          }
          final tiers = <ClaudeTier>{for (final a in c.accounts) a.tier};
          final tierText = [
            if (tiers.contains(ClaudeTier.premium)) l10n.clTierWordPremium,
            if (tiers.contains(ClaudeTier.standard)) l10n.clTierWordStandard,
          ].join(' ${l10n.clAnd} ');
          final failedOne = c.pastDue;
          final status = failedOne != null
              ? MtStatusWord(l10n.clStateFailed, kind: MtStatusKind.warn)
              : MtStatusWord(l10n.clActiveCount(c.charging.length));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              head(
                l10n.clSvcSub(tierText, context.money(c.monthTotalCents)),
                status,
              ),
              const SizedBox(height: 12),
              ClaudeBandActions(claude: c, nav: nav),
            ],
          );
        },
      ),
    );
  }
}

/// A failed Claude charge, shown first on Planes (mockup 06).
class ClaudeFailedAlarm extends StatelessWidget {
  const ClaudeFailedAlarm({
    required this.account,
    required this.onChangeCard,
    super.key,
  });

  final ClaudeAccount account;
  final VoidCallback? onChangeCard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = account;
    return MtAlarm(
      lead: l10n.clFailedLead,
      body: Text(
        l10n.clFailedBody(
          context.tierWord(a.tier),
          context.money(a.amountDueCents ?? a.priceCents ?? 0),
          a.paymentFailedAt == null ? '' : context.dayMonth(a.paymentFailedAt!),
        ),
      ),
      action: context.serverAllows(ServerFeature.seatPortal)
          ? MtBtn(
              label: l10n.clChangeCard,
              onPressed: onChangeCard,
              expand: true,
            )
          : null,
    );
  }
}
