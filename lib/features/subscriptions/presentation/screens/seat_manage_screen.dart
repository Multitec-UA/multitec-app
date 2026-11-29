import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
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
    return BlocConsumer<ClaudeSeatCubit, ClaudeSeatViewState>(
      listenWhen: (a, b) => a.redirectUrl != b.redirectUrl,
      listener: (context, s) {
        if (s.redirectUrl != null) openExternal(context, s.redirectUrl!);
      },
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
            if (seat.state.canRequest &&
                !seat.capacity.isFull &&
                serverAllows(ServerFeature.seatRequest))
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
            if (seat.state == ClaudeSeatState.cancelling &&
                serverAllows(ServerFeature.seatResume)) ...[
              FilledButton(
                onPressed: s.action == SeatAction.resuming
                    ? null
                    : context.read<ClaudeSeatCubit>().resume,
                child: Text(l10n.seatReactivate),
              ),
              const SizedBox(height: 16),
            ],
            if (seat.state == ClaudeSeatState.active &&
                serverAllows(ServerFeature.seatCancel)) ...[
              OutlinedButton(
                onPressed: onCancel,
                child: Text(l10n.seatCancelBtn),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: Text(
                  l10n.seatManageSentence(
                    MtFormat.date(
                      context,
                      ClaudeSeat.endIfCancelled(clock(), seat.nextChargeAt),
                    ),
                  ),
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    height: 1.4,
                    color: c.textDim,
                  ),
                ),
              ),
            ],
            MtSectionHeader(l10n.seatTimelineTitle),
            const SizedBox(height: 12),
            MtHexTimeline(
              current: seat.state == ClaudeSeatState.requested ? 0 : 3,
              steps: [
                MtStep(
                  title: l10n.seatTimelineRequested,
                  subtitle: l10n.seatTimelineRequestedSub,
                ),
                MtStep(
                  title: l10n.seatTimelinePaid,
                  subtitle: l10n.seatTimelinePaidSub,
                ),
                MtStep(
                  title: l10n.seatTimelineActive,
                  subtitle: l10n.seatTimelineActiveSub,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.seatCapTitle,
                  style: TextStyle(fontWeight: FontWeight.w700, color: c.text),
                ),
                Flexible(
                  child: Text(
                    l10n.seatCapLeft(seat.capacity.free, seat.capacity.total),
                    textAlign: TextAlign.end,
                    style: TextStyle(color: c.textDim),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: seat.capacity.total == 0
                    ? 0
                    : seat.capacity.free / seat.capacity.total,
                minHeight: 8,
                color: c.accent,
                backgroundColor: c.line,
              ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.seatIndependentTitle.toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.seatIndependentBody,
                    style: TextStyle(height: 1.4, color: c.textDim),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            MtActionTile(
              icon: Icons.swap_horiz_rounded,
              title: l10n.seatChangeTierTitle,
              subtitle: l10n.seatChangeTierBody,
              onTap: null,
            ),
            const SizedBox(height: 8),
            MtSectionHeader(l10n.seatManagePortalSection),
            const SizedBox(height: 4),
            // The seat's own Stripe customer: its card and its monthly
            // receipts, which the fee's portal does not show.
            if (serverAllows(ServerFeature.seatPortal))
              MtActionTile(
                icon: Icons.credit_card,
                title: l10n.seatManagePortalBtn,
                subtitle: l10n.commonOpensStripe,
                external: true,
                onTap: () => (onOpenPortal ?? openSeatPortal)(context),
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
          children: [
            // "Mantener mi plaza" that the member finishes in Stripe.
            if (s.inStripe == SeatInStripe.resume && s.redirectUrl != null) ...[
              MtActionTile(
                icon: Icons.open_in_new_rounded,
                title: l10n.inStripeTitle,
                subtitle: l10n.inStripeResumeSeatBody,
                external: true,
                onTap: () => openExternal(context, s.redirectUrl!),
              ),
              const SizedBox(height: 12),
            ],
            ...kids,
          ],
        );
      },
    );
  }
}
