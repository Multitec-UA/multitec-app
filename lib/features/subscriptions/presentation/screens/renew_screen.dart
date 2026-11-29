import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

/// Mockups 04 and 04b. Renewal is offered only for expiring, expired and
/// no-auto-renew fees; an auto-renewing fee gets "nothing to do".
class RenewScreen extends StatelessWidget {
  const RenewScreen({this.clock = DateTime.now, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocListener<RenewalCubit, RenewalState>(
      listenWhen: (a, b) => a.phase != b.phase,
      listener: (context, s) {
        if (s.phase == RenewalPhase.redirect && s.checkoutUrl != null) {
          openExternal(context, s.checkoutUrl!);
        }
      },
      child: SubscriptionsScaffold(
        title: l10n.renewTitle,
        showUpdated: false,
        clock: clock,
        children: (context, state) {
          final m = state.membership!;
          if (!m.state.canRenew) return _auto(context, m);
          // Only the member's renewal link keeps the paid days; without it
          // the screen promises nothing about them.
          final keepsDays = serverAllows(ServerFeature.renewKeepsDays);
          return [
            const SizedBox(height: 8),
            MtHexStepper(
              labels: [l10n.stepReview, l10n.stepPay, l10n.stepDone],
              current: 0,
            ),
            MtPageTitle(
              l10n.renewHeading,
              subtitle: m.state == MembershipState.expired
                  ? l10n.renewIntroExpired
                  : keepsDays
                  ? l10n.renewIntroExpiring(m.daysLeft(clock()) ?? 0)
                  : l10n.renewIntroExpiringPlain(m.daysLeft(clock()) ?? 0),
            ),
            BlocBuilder<RenewalCubit, RenewalState>(
              builder: (context, r) {
                final q = r.quote;
                if (q == null) {
                  return r.phase == RenewalPhase.failure
                      ? MtEmptyState(
                          title: l10n.errorCardTitle,
                          body: l10n.errorCardBody,
                          actionLabel: l10n.retry,
                          onAction: context.read<RenewalCubit>().loadQuote,
                        )
                      : const MtSkeleton(height: 220, radius: 14);
                }
                final amount = MtFormat.money(
                  context,
                  q.amountCents,
                  q.currency,
                );
                final now = clock();
                final newDate = MtFormat.date(
                  context,
                  keepsDays
                      ? q.newPaidUntil
                      : DateTime(now.year + 1, now.month, now.day),
                );
                return Column(
                  children: [
                    _QuoteCard(
                      rows: [
                        (
                          l10n.renewRowLeft,
                          l10n.renewRowDaysValue(m.daysLeft(clock()) ?? 0),
                        ),
                        if (q.currentPaidUntil != null)
                          (
                            l10n.renewRowEnds,
                            MtFormat.date(context, q.currentPaidUntil!),
                          ),
                        (l10n.renewRowPay, amount),
                      ],
                      noLossHeader: keepsDays
                          ? l10n.renewNoLossHeader
                          : l10n.renewNewYearHeader,
                      newDateLabel: l10n.renewNewDateLabel,
                      newDate: newDate,
                      explanation:
                          keepsDays &&
                              q.currentPaidUntil != null &&
                              q.daysKept > 0
                          ? l10n.renewRunning(
                              MtFormat.date(context, q.currentPaidUntil!),
                            )
                          : m.state == MembershipState.expired
                          ? l10n.renewEnded
                          : l10n.renewStartsOnPayment,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: c.inkRaised,
                        borderRadius: context.mtShape.radiusLg,
                        border: Border.all(color: c.line),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${l10n.renewNoSurprises} ',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: c.accent,
                              ),
                            ),
                            TextSpan(
                              text: l10n.renewNoSurprisesBody(amount, newDate),
                            ),
                          ],
                        ),
                        style: TextStyle(height: 1.45, color: c.text),
                      ),
                    ),
                  ],
                );
              },
            ),
          ];
        },
        bottom: (context, state) {
          if (!state.membership!.state.canRenew) return null;
          return BlocBuilder<RenewalCubit, RenewalState>(
            builder: (context, r) {
              final q = r.quote;
              final busy = r.phase == RenewalPhase.starting;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: q == null || busy
                          ? null
                          : context.read<RenewalCubit>().confirm,
                      child: Text(
                        q == null
                            ? l10n.renewTitle
                            : l10n.renewContinue(
                                MtFormat.money(
                                  context,
                                  q.amountCents,
                                  q.currency,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.text,
                        side: BorderSide(color: c.line, width: 2),
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l10n.renewNotNow),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<Widget> _auto(BuildContext context, MembershipSubscription m) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final until = m.paidUntil;
    return [
      MtPageTitle(
        l10n.renewAutoHeading,
        kicker: l10n.renewAutoTitle,
        subtitle: until == null
            ? null
            : l10n.renewAutoBody(
                MtFormat.date(context, until),
                MtFormat.money(context, m.amountCents, m.currency),
              ),
      ),
      Text(
        l10n.renewAutoNote,
        style: TextStyle(
          fontSize: MtFontSize.base,
          height: 1.4,
          color: c.textDim,
        ),
      ),
    ];
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.rows,
    required this.noLossHeader,
    required this.newDateLabel,
    required this.newDate,
    required this.explanation,
  });

  final List<(String, String)> rows;
  final String noLossHeader;
  final String newDateLabel;
  final String newDate;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final mono = TextStyle(
      fontFamily: MtTypography.mono,
      fontSize: MtFontSize.md,
      fontWeight: FontWeight.w700,
      color: c.text,
      fontFeatures: MtTypography.tabularFigures,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      r.$1,
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        color: c.textDim,
                      ),
                    ),
                  ),
                  Text(r.$2, style: mono),
                ],
              ),
            ),
          Divider(height: 24, color: c.line),
          Text(
            noLossHeader.toUpperCase(),
            style: TextStyle(
              fontSize: MtFontSize.base,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
              color: c.accent,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  newDateLabel,
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              Text(newDate, style: mono.copyWith(color: c.accent)),
            ],
          ),
          const SizedBox(height: 8),
          Text(explanation, style: TextStyle(height: 1.4, color: c.textDim)),
        ],
      ),
    );
  }
}
