import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

/// Mockup 19: where is my application. Pending, approved, rejected or
/// refunded.
class ApplicationScreen extends StatelessWidget {
  const ApplicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return SubscriptionsScaffold(
      title: l10n.applicationTitle,
      showUpdated: false,
      children: (context, state) {
        final m = state.membership!;
        final outcome = m.application;
        if (outcome == null) {
          return [
            const SizedBox(height: 48),
            MtEmptyState(title: l10n.applicationNone),
          ];
        }
        final steps = [
          MtStep(
            title: l10n.applicationPaid,
            subtitle: l10n.applicationPaidSub,
          ),
          MtStep(
            title: l10n.applicationReview,
            subtitle: l10n.applicationReviewSub,
          ),
          MtStep(
            title: l10n.applicationWelcome,
            subtitle: l10n.applicationWelcomeSub,
          ),
        ];
        return switch (outcome) {
          ApplicationOutcome.pending => [
            MtPageTitle(
              l10n.applicationHeading,
              kicker: l10n.feeKicker,
              subtitle: m.applicationHoursLeft == null
                  ? null
                  : l10n.applicationPendingLeft(m.applicationHoursLeft!),
            ),
            MtHexTimeline(steps: steps, current: 1),
          ],
          ApplicationOutcome.approved => [
            MtPageTitle(
              l10n.applicationApprovedHeading,
              kicker: l10n.feeKicker,
              subtitle: l10n.applicationApprovedBody,
            ),
            MtHexTimeline(steps: steps, current: 3),
          ],
          ApplicationOutcome.rejected => _ended(
            context,
            l10n.applicationRejectedHeading,
            l10n.applicationRejectedBody,
            Icons.close_rounded,
            c,
          ),
          ApplicationOutcome.refunded => _ended(
            context,
            l10n.applicationRefundedHeading,
            l10n.applicationRefundedBody,
            Icons.undo_rounded,
            c,
          ),
        };
      },
    );
  }

  List<Widget> _ended(
    BuildContext context,
    String title,
    String body,
    IconData icon,
    MtColors c,
  ) => [
    const SizedBox(height: 32),
    Center(
      child: MtHexDot(
        color: c.stateOff,
        size: 96,
        child: Icon(icon, size: 44, color: c.onStateOff),
      ),
    ),
    const SizedBox(height: 24),
    Text(
      title,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: MtFontSize.lg,
        fontWeight: FontWeight.w700,
        color: c.text,
      ),
    ),
    const SizedBox(height: 12),
    Text(
      body,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: MtFontSize.md, height: 1.4, color: c.textDim),
    ),
  ];
}
