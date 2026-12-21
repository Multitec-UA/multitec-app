import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_service_band.dart';

/// "Tus suscripciones" on a phone: the Claude band, then the fee row.
class ServicesSubscriptions extends StatelessWidget {
  const ServicesSubscriptions({
    required this.subs,
    required this.claudeNav,
    this.onFee,
    super.key,
  });

  final SubscriptionsState subs;
  final ClaudeNav claudeNav;
  final VoidCallback? onFee;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = subs.membership;
    final isMember = subs.profile?.role.isMember ?? true;
    final active =
        m != null &&
        m.paidUntil != null &&
        (m.state == MembershipState.active ||
            m.state == MembershipState.noAutoRenew ||
            m.state == MembershipState.expiring);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Semantics(
            headingLevel: 2,
            child: Text(
              l10n.svGroupSubs.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.sm,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: context.mtColors.text,
              ),
            ),
          ),
        ),
        ClaudeServiceBand(
          claude: subs.claude,
          nav: claudeNav,
          isMember: isMember,
          failed: subs.claudeMissing,
          onRetry: context.read<SubscriptionsCubit>().load,
        ),
        const SizedBox(height: 12),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MtListRow(
            leading: const MtHexIcon(Icons.euro),
            title: l10n.plFeeTitle,
            subtitle: active
                ? l10n.svFeeSub(MtFormat.date(context, m.paidUntil!))
                : (isMember ? null : l10n.svFeeSubNone),
            status: active ? MtStatusWord(l10n.clStateActive) : null,
            onTap: onFee,
            last: true,
          ),
        ),
      ],
    );
  }
}

/// "Tus suscripciones" on a desktop: the Claude band (8 columns) and the
/// fee card (4) in one row.
class ServicesDesktopSubscriptions extends StatelessWidget {
  const ServicesDesktopSubscriptions({
    required this.subs,
    required this.claudeNav,
    this.onFee,
    super.key,
  });

  final SubscriptionsState subs;
  final ClaudeNav claudeNav;
  final VoidCallback? onFee;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final m = subs.membership;
    final isMember = subs.profile?.role.isMember ?? true;
    final active =
        m != null &&
        m.paidUntil != null &&
        (m.state == MembershipState.active ||
            m.state == MembershipState.noAutoRenew ||
            m.state == MembershipState.expiring);
    final fee = MtBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.plFeeTitle.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.82,
                    color: c.accent,
                  ),
                ),
              ),
              if (active) MtStatusWord(l10n.clStateActive),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            active
                ? l10n.svFeeSub(MtFormat.date(context, m.paidUntil!))
                : (isMember ? l10n.plFeeTitle : l10n.svFeeSubNone),
            style: TextStyle(
              fontSize: MtFontSize.md,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: c.text,
            ),
          ),
          const SizedBox(height: 24),
          // The row shares one height: the button sits on the card's
          // bottom edge, like the band's (mockup 02).
          const Spacer(),
          MtBtn(
            label: isMember ? l10n.feeActManage : l10n.svFeeSubNone,
            kind: MtBtnKind.line,
            onPressed: onFee,
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MtSectionTitle(l10n.svGroupSubs, top: 0),
        MtGrid(
          spans: const [8, 4],
          // DESKTOP.md §5: this row is equal height (R4-desktop 7).
          equalHeight: true,
          children: [
            ClaudeServiceBand(
              claude: subs.claude,
              nav: claudeNav,
              isMember: isMember,
              failed: subs.claudeMissing,
              onRetry: context.read<SubscriptionsCubit>().load,
            ),
            fee,
          ],
        ),
      ],
    );
  }
}
