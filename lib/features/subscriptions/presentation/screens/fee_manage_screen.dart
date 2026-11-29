import 'package:flutter/material.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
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

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.date,
    required this.label,
    required this.amount,
    this.onDownload,
  });

  final String date;
  final String label;
  final String amount;
  final VoidCallback? onDownload;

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
                  fontSize: MtFontSize.md,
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
            fontSize: MtFontSize.md,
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
