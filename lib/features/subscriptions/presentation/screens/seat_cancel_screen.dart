import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/in_stripe_done.dart';

/// Mockups 10 and 10b: cancel the Claude seat in two steps, then the result.
/// Same order as the fee flow: "Mantener mi plaza" is always the primary
/// button.
class SeatCancelScreen extends StatefulWidget {
  const SeatCancelScreen({
    required this.onDone,
    this.initialStep = 0,
    this.autoConfirm = false,
    this.clock = DateTime.now,
    super.key,
  });

  final VoidCallback onDone;

  /// Demo only (`?step=2`): open on the second step.
  final int initialStep;

  /// Demo only (`?step=done`): confirm as soon as the seat is loaded.
  final bool autoConfirm;
  final Clock clock;

  @override
  State<SeatCancelScreen> createState() => _SeatCancelScreenState();
}

class _SeatCancelScreenState extends State<SeatCancelScreen> {
  late int _step = widget.initialStep;
  bool _confirmed = false;

  Widget _wide(Widget w) => SizedBox(width: double.infinity, child: w);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ClaudeSeatCubit, ClaudeSeatViewState>(
      listenWhen: (a, b) =>
          a.redirectUrl != b.redirectUrl || (a.seat == null && b.seat != null),
      listener: (context, s) {
        if (s.redirectUrl != null) openExternal(context, s.redirectUrl!);
        if (widget.autoConfirm && !_confirmed && s.seat != null) {
          setState(() => _confirmed = true);
          context.read<ClaudeSeatCubit>().cancel();
        }
      },
      builder: (context, s) {
        final seat = s.seat;
        final now = widget.clock();
        final lastDay = seat == null
            ? null
            : seat.accessUntil ??
                  ClaudeSeat.endIfCancelled(now, seat.nextChargeAt);
        final until = lastDay == null ? '' : MtFormat.date(context, lastDay);

        // The server could not make the change: the member finishes it in
        // Stripe.
        if (s.inStripe != SeatInStripe.none && s.redirectUrl != null) {
          return InStripeDone(
            title: l10n.seatCancelBtn,
            body: s.inStripe == SeatInStripe.cancel
                ? l10n.inStripeCancelSeatBody
                : l10n.inStripeResumeSeatBody,
            url: s.redirectUrl!,
            onDone: widget.onDone,
          );
        }

        if (_confirmed &&
            seat != null &&
            seat.state == ClaudeSeatState.cancelling &&
            s.action == SeatAction.idle) {
          return _done(context, s, until);
        }

        return MtScreen(
          title: l10n.seatCancelBtn,
          bottom: seat == null
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _wide(
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.seatCancelKeepBtn),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _wide(
                      _step == 0
                          ? OutlinedButton(
                              onPressed: () => setState(() => _step = 1),
                              child: Text(l10n.seatCancelContinue),
                            )
                          : OutlinedButton(
                              onPressed: s.action == SeatAction.cancelling
                                  ? null
                                  : () {
                                      setState(() => _confirmed = true);
                                      context.read<ClaudeSeatCubit>().cancel();
                                    },
                              child: Text(l10n.seatCancelConfirmBtn),
                            ),
                    ),
                  ],
                ),
          children: [
            const SizedBox(height: 8),
            MtHexStepper(
              labels: [l10n.stepWhatHappens, l10n.stepConfirm],
              current: _step,
            ),
            MtPageTitle(
              _step == 0 ? l10n.seatCancelHeading : l10n.cancelConfirmHeading,
              subtitle: _step == 0 ? l10n.seatCancelIntro : null,
            ),
            if (seat == null)
              s.status.isFailure
                  ? MtEmptyState(
                      title: l10n.errorCardTitle,
                      body: l10n.errorCardBody,
                      icon: Icons.cloud_off_rounded,
                      actionLabel: l10n.retry,
                      onAction: context.read<ClaudeSeatCubit>().load,
                    )
                  : const MtSkeleton(height: 320, radius: 14)
            else if (_step == 0)
              ..._consequences(context, seat, lastDay!, until)
            else
              ..._confirm(context, seat, until),
          ],
        );
      },
    );
  }

  /// Mockup 10: the five things that happen, each with its detail.
  List<Widget> _consequences(
    BuildContext context,
    ClaudeSeat seat,
    DateTime lastDay,
    String until,
  ) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final chargeDay = MtFormat.dayMonth(
      context,
      DateTime(lastDay.year, lastDay.month, lastDay.day + 1),
    );
    final price = seat.monthlyPriceCents;
    final rows = [
      (
        Icons.check_rounded,
        l10n.seatCancelRowKeeps(MtFormat.dayMonth(context, lastDay)),
        price == null
            ? l10n.seatCancelRowKeepsDetailNoAmount
            : l10n.seatCancelRowKeepsDetail(
                MtFormat.money(context, price, seat.currency),
              ),
      ),
      (
        Icons.close_rounded,
        l10n.seatCancelRowCharges,
        l10n.seatCancelRowChargesDetail(chargeDay),
      ),
      (
        Icons.star_rounded,
        l10n.seatCancelRowAccess,
        l10n.seatCancelRowAccessDetail,
      ),
      (
        Icons.swap_horiz_rounded,
        l10n.seatCancelRowPlan,
        l10n.seatCancelRowPlanDetail,
      ),
      (
        Icons.groups_rounded,
        l10n.seatCancelRowFree,
        l10n.seatCancelRowFreeDetail,
      ),
    ];
    return [
      for (var i = 0; i < rows.length; i++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: i == rows.length - 1
                ? null
                : Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MtHexDot(
                color: c.line,
                size: 36,
                child: Icon(rows[i].$1, size: 20, color: c.text),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rows[i].$2,
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rows[i].$3,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        height: 1.4,
                        color: c.textDim,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
  }

  /// Mockup 10b: what is confirmed, and what the Planes card says after.
  List<Widget> _confirm(BuildContext context, ClaudeSeat seat, String until) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final tier = seat.tier == ClaudeTier.premium
        ? l10n.seatTierPremium
        : l10n.seatTierStandard;
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: c.inkRaised,
          borderRadius: context.mtShape.radiusXl,
          border: Border.all(color: c.line),
        ),
        child: Column(
          children: [
            _Row(l10n.seatCancelRowSeat, l10n.seatCancelPlanName(tier)),
            _Row(l10n.seatCancelRowUntil, until),
            _Row(l10n.cancelRowFuture, l10n.cancelRowNone, last: true),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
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
                text: '${l10n.seatCancelAfterLabel} ',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.accent),
              ),
              TextSpan(
                text: l10n.seatCancelAfter(
                  MtFormat.dayMonth(
                    context,
                    seat.accessUntil ??
                        ClaudeSeat.endIfCancelled(
                          widget.clock(),
                          seat.nextChargeAt,
                        ),
                  ),
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: MtFontSize.base,
            height: 1.45,
            color: c.text,
          ),
        ),
      ),
    ];
  }

  Widget _done(BuildContext context, ClaudeSeatViewState s, String until) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return MtScreen(
      title: l10n.seatCancelBtn,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _wide(
            FilledButton(
              onPressed: widget.onDone,
              child: Text(l10n.cancelBackToPlans),
            ),
          ),
          const SizedBox(height: 8),
          _wide(
            OutlinedButton(
              onPressed: s.action == SeatAction.resuming
                  ? null
                  : () async {
                      final cubit = context.read<ClaudeSeatCubit>();
                      await cubit.resume();
                      // A resume finished in Stripe stays on this screen,
                      // which then says so.
                      if (context.mounted &&
                          cubit.state.inStripe == SeatInStripe.none &&
                          cubit.state.failure == null) {
                        widget.onDone();
                      }
                    },
              child: Text(l10n.seatReactivate),
            ),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 48),
        Center(
          child: MtHexDot(
            color: c.accent,
            size: 96,
            child: Icon(Icons.check_rounded, size: 48, color: c.onAccent),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.seatCancelDoneTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.lg,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.seatCancelDoneBody(until),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.md,
            height: 1.4,
            color: c.textDim,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: MtFontSize.md, color: c.textDim),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
