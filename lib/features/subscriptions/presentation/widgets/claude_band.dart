import 'package:flutter/material.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';

/// Where the Claude band's buttons lead. The router supplies it.
class ClaudeNav {
  const ClaudeNav({
    required this.manage,
    required this.choose,
    required this.add,
    required this.portal,
    this.waitlist,
    this.join,
  });

  factory ClaudeNav.none() {
    void nop() {}
    return ClaudeNav(manage: nop, choose: nop, add: nop, portal: (_) {});
  }

  /// The manage screen (mockup 07).
  final VoidCallback manage;

  /// First account: Estándar or Premium (mockup 08).
  final VoidCallback choose;

  /// Another account (mockup 09).
  final VoidCallback add;

  /// Card and receipts of one account (Stripe portal).
  final void Function(String accountId) portal;

  /// "Avisarme" when the programme is full; null hides it.
  final VoidCallback? waitlist;

  /// "Únete a Multitec" for a visitor (R3-2); null where the screen already
  /// offers it (Planes, under the fee card).
  final VoidCallback? join;
}

/// The Claude band of Planes (`MtClaudeBand`): sells both tiers without an
/// account, lists every account with its own espacio and date otherwise.
class ClaudeBand extends StatelessWidget {
  const ClaudeBand({
    required this.claude,
    required this.nav,
    this.isMember = true,
    this.offline = false,
    this.failed = false,
    this.onRetry,
    super.key,
  });

  /// Null while loading or when it could not be read ([failed]).
  final ClaudeAccounts? claude;
  final ClaudeNav nav;
  final bool isMember;
  final bool offline;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = claude;
    return MtBandSurface(
      child: Builder(
        builder: (context) {
          if (c == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MtBandKicker(),
                MtBandTitle(failed ? l10n.errorCardTitle : l10n.clYourAccount),
                if (failed) ...[
                  const SizedBox(height: 4),
                  _Dim(l10n.errorCardBody),
                  if (onRetry != null) ...[
                    const SizedBox(height: 12),
                    MtBtn(
                      label: l10n.retry,
                      onPressed: onRetry,
                      kind: MtBtnKind.line,
                      expand: true,
                    ),
                  ],
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: MtSkeleton(height: 64),
                  ),
              ],
            );
          }
          if (c.isEmpty) {
            return ClaudeSell(
              claude: c,
              nav: nav,
              isMember: isMember,
              offline: offline,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MtBandKicker(),
              MtBandTitle(
                c.count == 1 ? l10n.clYourAccount : l10n.clYourAccounts,
                count: c.count,
              ),
              const SizedBox(height: 12),
              for (final a in c.accounts) MtSeatRow(account: a),
              MtMonthTotal(
                cents: c.monthTotalCents,
                note: context.claudeNextLine(c),
              ),
              const SizedBox(height: 12),
              ClaudeBandActions(claude: c, nav: nav, offline: offline),
            ],
          );
        },
      ),
    );
  }
}

/// "Gestionar" (filled) and "Añadir cuenta" (outline) while there is room;
/// when there is none the button goes and one dim sentence says why.
class ClaudeBandActions extends StatelessWidget {
  const ClaudeBandActions({
    required this.claude,
    required this.nav,
    this.offline = false,
    super.key,
  });

  final ClaudeAccounts claude;
  final ClaudeNav nav;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final manage = MtBtn(
      label: l10n.clManage,
      onPressed: offline ? null : nav.manage,
      expand: true,
    );
    final canAdd =
        claude.canAdd && context.serverAllows(ServerFeature.seatRequest);
    if (canAdd) {
      final add = MtBtn(
        label: l10n.clAdd,
        icon: Icons.add,
        kind: MtBtnKind.outline,
        onPressed: offline ? null : nav.add,
        expand: true,
      );
      // Desktop: side by side at their own widths (DK1-7).
      if (context.isDesktop) {
        return Wrap(spacing: 8, runSpacing: 8, children: [manage, add]);
      }
      // Side by side only when "Añadir cuenta" fits on one line in half the
      // band; otherwise one under the other (R2-5).
      return LayoutBuilder(
        builder: (context, box) {
          final label = TextPainter(
            text: TextSpan(
              text: l10n.clAdd,
              style: const TextStyle(
                fontFamily: MtTypography.family,
                fontSize: MtFontSize.base,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          // Icon 18 + gap 8 + padding 2 x 20 + border 2 x 2.
          final needed = label.width + 18 + 8 + 40 + 4;
          label.dispose();
          if ((box.maxWidth - 8) / 2 >= needed) {
            return Row(
              children: [
                Expanded(child: manage),
                const SizedBox(width: 8),
                Expanded(child: add),
              ],
            );
          }
          return Column(children: [manage, const SizedBox(height: 8), add]);
        },
      );
    }
    final why = claudeAddBlockedNote(context, claude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        manage,
        if (why != null) ...[const SizedBox(height: 12), _Dim(why)],
      ],
    );
  }
}

/// Why "Añadir" is not offered, in one sentence; null when there is no need
/// to say anything.
String? claudeAddBlockedNote(BuildContext context, ClaudeAccounts c) {
  final l10n = context.l10n;
  switch (c.addBlocked) {
    case ClaudeAddBlocked.allWorkspacesTaken:
      final ending = c.cancelling.firstOrNull;
      if (ending?.accessUntil != null) {
        return l10n.clFullEndsNote(
          context.tierWord(ending!.tier),
          context.dayMonth(ending.accessUntil!),
        );
      }
      // One account per espacio is the rule, but a member can also be in an
      // espacio without a paid account (an invitation, the owner): then
      // "one in each" would be false.
      return c.count >= 2 ? l10n.clFullNote : l10n.clFullNoteMember;
    case ClaudeAddBlocked.programmeFull:
      return l10n.clProgrammeFullNote;
    case ClaudeAddBlocked.noWorkspace:
      // The reason and what to do, not the title again (R4-design 6).
      return l10n.clNoWorkspaceNote;
    case ClaudeAddBlocked.notMember:
      return l10n.clNotMemberNote;
    case ClaudeAddBlocked.unknown:
    case null:
      return null;
  }
}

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
          _Dim(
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
          _Dim(l10n.clNotMemberNote),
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
        _Dim(free == null ? l10n.clSellNoteNoCount : l10n.clSellNote('$free')),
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

class _Dim extends StatelessWidget {
  const _Dim(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: MtFontSize.sm,
      height: 1.45,
      color: context.mtColors.textDim,
    ),
  );
}
