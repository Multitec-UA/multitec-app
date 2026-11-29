import 'package:flutter/material.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

/// Mockup 03: my year, cancel above the fold, card and invoices in Stripe.
class FeeManageScreen extends StatelessWidget {
  const FeeManageScreen({
    required this.onCancel,
    required this.onRenew,
    required this.onJoin,
    this.onOpenPortal,
    this.clock = DateTime.now,
    super.key,
  });

  final VoidCallback onCancel;
  final VoidCallback onRenew;
  final VoidCallback onJoin;
  final Future<void> Function(BuildContext)? onOpenPortal;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SubscriptionsScaffold(
      title: l10n.feeManageTitle,
      clock: clock,
      children: (context, state) {
        final m = state.membership!;
        final now = clock();
        final c = context.mtColors;
        if (m.state == MembershipState.notMember ||
            m.state == MembershipState.pendingApproval) {
          return [
            const SizedBox(height: 32),
            MtEmptyState(
              title: l10n.feeSentNone,
              actionLabel: serverAllows(ServerFeature.join)
                  ? l10n.feeActJoin
                  : null,
              onAction: serverAllows(ServerFeature.join) ? onJoin : null,
            ),
          ];
        }
        final open = onOpenPortal ?? openBillingPortal;
        if (context.isDesktop) {
          return _desktop(context, m, now, open, onRenew, onCancel);
        }
        return [
          FeeSubscriptionCard(
            membership: m,
            now: now,
            nav: PlanesNavigation.none(),
            manage: true,
          ),
          const SizedBox(height: 16),
          if (m.state.canRenew && serverAllows(ServerFeature.renew)) ...[
            FilledButton(
              onPressed: onRenew,
              child: Text(
                m.state == MembershipState.expired
                    ? l10n.feeActRejoin
                    : l10n.feeActRenew,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (m.autoRenew && serverAllows(ServerFeature.cancel)) ...[
            OutlinedButton(onPressed: onCancel, child: Text(l10n.feeCancelBtn)),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              child: Text(
                l10n.feeCancelNote,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.4,
                  color: c.textDim,
                ),
              ),
            ),
          ],
          MtSectionHeader(l10n.feeCardSection),
          const SizedBox(height: 4),
          if (serverAllows(ServerFeature.portal))
            MtActionTile(
              icon: Icons.credit_card,
              title: l10n.feeCardChange,
              subtitle: l10n.commonOpensStripe,
              external: true,
              onTap: () => open(context),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              l10n.feeCardNote,
              style: TextStyle(
                fontSize: MtFontSize.base,
                height: 1.4,
                color: c.textDim,
              ),
            ),
          ),
          MtSectionHeader(l10n.feePaymentsSection),
          const SizedBox(height: 4),
          // Unknown is not the same as none: a money screen never claims
          // zero receipts when it could not read them.
          if (m.invoicesUnavailable || m.invoices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                m.invoicesUnavailable
                    ? l10n.feePaymentsUnavailable
                    : l10n.feeNoPayments,
                style: TextStyle(color: c.textDim, height: 1.4),
              ),
            ),
          for (final inv in m.invoices) ...[
            _InvoiceRow(
              date: MtFormat.date(context, inv.issuedAt),
              label: l10n.feeAnnual,
              amount: MtFormat.money(context, inv.amountCents, inv.currency),
              onDownload: inv.pdfUrl == null
                  ? null
                  : () => openExternal(context, inv.pdfUrl!),
            ),
            Divider(color: c.line),
          ],
        ];
      },
    );
  }
}

/// Desktop (DESKTOP.md §7, mockup 06): the fee card, then "Tarjeta y
/// recibos" and "Pagos" side by side, then cancelling as a danger zone with
/// the button at its own width on the right (DK1-7).
List<Widget> _desktop(
  BuildContext context,
  MembershipSubscription m,
  DateTime now,
  Future<void> Function(BuildContext) open,
  VoidCallback onRenew,
  VoidCallback onCancel,
) {
  final l10n = context.l10n;
  final c = context.mtColors;
  final note = TextStyle(
    fontSize: MtFontSize.sm,
    height: 1.45,
    color: c.textDim,
  );
  return [
    FeeSubscriptionCard(
      membership: m,
      now: now,
      nav: PlanesNavigation.none(),
      manage: true,
    ),
    if (m.state.canRenew && serverAllows(ServerFeature.renew)) ...[
      const SizedBox(height: 16),
      MtBtn(
        label: m.state == MembershipState.expired
            ? l10n.feeActRejoin
            : l10n.feeActRenew,
        onPressed: onRenew,
      ),
    ],
    const SizedBox(height: 32),
    MtGrid(
      spans: const [6, 6],
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MtSectionTitle(l10n.feeCardSection, top: 0),
            if (serverAllows(ServerFeature.portal))
              MtBox(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MtListRow(
                  leading: const MtHexIcon(Icons.credit_card),
                  title: l10n.feeCardChange,
                  subtitle: l10n.commonOpensStripe,
                  trail: MtRowTrail.external,
                  last: true,
                  onTap: () => open(context),
                ),
              ),
            const SizedBox(height: 12),
            Text(l10n.feeCardNote, style: note),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MtSectionTitle(l10n.feePaymentsSection, top: 0),
            MtBox(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: m.invoicesUnavailable || m.invoices.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        m.invoicesUnavailable
                            ? l10n.feePaymentsUnavailable
                            : l10n.feeNoPayments,
                        style: note,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < m.invoices.length; i++)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              border: i == m.invoices.length - 1
                                  ? null
                                  : Border(bottom: BorderSide(color: c.line)),
                            ),
                            child: _InvoiceRow(
                              date: MtFormat.date(
                                context,
                                m.invoices[i].issuedAt,
                              ),
                              label: l10n.feeAnnual,
                              amount: MtFormat.money(
                                context,
                                m.invoices[i].amountCents,
                                m.invoices[i].currency,
                              ),
                              compact: true,
                              onDownload: m.invoices[i].pdfUrl == null
                                  ? null
                                  : () => openExternal(
                                      context,
                                      m.invoices[i].pdfUrl!,
                                    ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ],
    ),
    if (m.autoRenew && serverAllows(ServerFeature.cancel)) ...[
      const SizedBox(height: 32),
      MtSectionTitle(l10n.feeCancelBtn, top: 0),
      // 16 like every other card, so the text edges line up, and the bold
      // line of mockup 06 above the note (R5-desktop 5).
      MtBox(
        child: Row(
          children: [
            Expanded(
              child: MtDangerText(
                title: l10n.feeCancelCardTitle,
                note: l10n.feeCancelNote,
              ),
            ),
            const SizedBox(width: 24),
            MtBtn(
              label: l10n.feeCancelBtn,
              kind: MtBtnKind.danger,
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    ],
  ];
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.date,
    required this.label,
    required this.amount,
    this.onDownload,
    this.compact = false,
  });

  final String date;
  final String label;
  final String amount;
  final VoidCallback? onDownload;

  /// Desktop card: 16 px figures.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: TextStyle(
                  fontSize: compact ? MtFontSize.base : MtFontSize.md,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              Text(label, style: TextStyle(color: c.textDim)),
            ],
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: compact ? MtFontSize.base : MtFontSize.md,
            fontWeight: FontWeight.w700,
            color: c.text,
            fontFamily: MtTypography.mono,
            fontFeatures: MtTypography.tabularFigures,
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: label,
          child: InkWell(
            onTap: onDownload,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: const MtHexagon(),
                color: c.line,
              ),
              child: Icon(Icons.download_rounded, size: 22, color: c.text),
            ),
          ),
        ),
      ],
    );
  }
}
