import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

/// Mockup 08: my Claude seat, cancel above the fold, Stripe for payments.
class SeatManageScreen extends StatelessWidget {
  const SeatManageScreen({
    required this.onCancel,
    required this.onRequest,
    this.onOpenPortal,
    this.clock = DateTime.now,
    super.key,
  });

  final VoidCallback onCancel;
  final VoidCallback onRequest;
  final Future<void> Function(BuildContext)? onOpenPortal;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocBuilder<ClaudeSeatCubit, ClaudeSeatViewState>(
      builder: (context, s) {
        final seat = s.seat;
        final List<Widget> kids;
        if (seat == null) {
          kids = [
            if (s.status.isFailure)
              MtEmptyState(
                title: l10n.errorCardTitle,
                body: l10n.errorCardBody,
                actionLabel: l10n.retry,
                onAction: context.read<ClaudeSeatCubit>().load,
              )
            else
              const MtSkeleton(height: 180, radius: 14),
          ];
        } else if (!seat.state.hasSeat) {
          kids = [
            SeatSubscriptionCard(
              seat: seat,
              now: clock(),
              nav: PlanesNavigation.none(),
              manage: true,
            ),
            const SizedBox(height: 16),
            if (seat.state.canRequest && !seat.capacity.isFull)
              FilledButton(
                onPressed: onRequest,
                child: Text(l10n.seatActRequest),
              ),
          ];
        } else {
          kids = [
            SeatSubscriptionCard(
              seat: seat,
              now: clock(),
              nav: PlanesNavigation.none(),
              manage: true,
            ),
            const SizedBox(height: 16),
            if (seat.state == ClaudeSeatState.cancelling) ...[
              FilledButton(
                onPressed: s.action == SeatAction.resuming
                    ? null
                    : context.read<ClaudeSeatCubit>().resume,
                child: Text(l10n.seatReactivate),
              ),
              const SizedBox(height: 16),
            ],
            if (seat.state == ClaudeSeatState.active) ...[
              OutlinedButton(
                onPressed: onCancel,
                child: Text(l10n.seatCancelBtn),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: Text(
                  l10n.seatCancelNote,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    height: 1.4,
                    color: c.textDim,
                  ),
                ),
              ),
            ],
            MtSectionHeader(l10n.seatManagePortalSection),
            const SizedBox(height: 4),
            MtActionTile(
              icon: Icons.credit_card,
              title: l10n.seatManagePortalBtn,
              subtitle: l10n.commonOpensStripe,
              external: true,
              onTap: () => (onOpenPortal ?? openBillingPortal)(context),
            ),
            Text(
              l10n.seatManagePortalNote,
              style: TextStyle(
                fontSize: MtFontSize.base,
                height: 1.4,
                color: c.textDim,
              ),
            ),
          ];
        }
        return MtScreen(
          title: l10n.seatManageTitle,
          onRefresh: context.read<ClaudeSeatCubit>().load,
          children: kids,
        );
      },
    );
  }
}
