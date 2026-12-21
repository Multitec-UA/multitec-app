import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';

/// Mockup 05: where the card goes. One idea: Stripe opens in the browser.
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({this.onOpenPortal, super.key});

  final Future<void> Function(BuildContext)? onOpenPortal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = onOpenPortal ?? _openBillingPortal;
    return MtScreen(
      title: l10n.payTitle,
      bottom: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => open(context),
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          label: Text(l10n.payOpen),
        ),
      ),
      children: [
        MtPageTitle(l10n.payHeading),
        MtHexTimeline(
          steps: [
            MtStep(title: l10n.payStep1, subtitle: l10n.payStep1Sub),
            MtStep(title: l10n.payStep2, subtitle: l10n.payStep2Sub),
            MtStep(title: l10n.payStep3, subtitle: l10n.payStep3Sub),
          ],
          current: 0,
        ),
      ],
    );
  }
}

/// Card and invoices live in the Stripe billing portal; the route opens it.
Future<void> _openBillingPortal(BuildContext context) =>
    context.read<MembershipActionsCubit>().openBillingPortal();
