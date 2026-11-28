import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

/// Mockup 19: where is my application. Paid, board review, welcome.
class ApplicationScreen extends StatelessWidget {
  const ApplicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SubscriptionsScaffold(
      title: l10n.applicationTitle,
      children: (context, state) {
        final pending =
            state.membership!.state == MembershipState.pendingApproval;
        if (!pending) {
          return [
            const SizedBox(height: 48),
            MtEmptyState(title: l10n.applicationNone),
          ];
        }
        return [
          MtPageTitle(l10n.applicationHeading, kicker: l10n.feeKicker),
          MtHexTimeline(
            current: 1,
            steps: [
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
            ],
          ),
        ];
      },
    );
  }
}
