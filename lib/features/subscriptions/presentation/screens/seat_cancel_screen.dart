import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

/// Mockups 10 and 10b: cancel the Claude seat in two steps, then the result.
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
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
        final until = seat == null
            ? ''
            : MtFormat.date(
                context,
                seat.accessUntil ??
                    ClaudeSeat.lastDay(
                      seat.nextChargeAt ?? ClaudeSeat.nextCharge(now),
                    ),
              );
        Widget wide(Widget w) => SizedBox(width: double.infinity, child: w);

        if (_confirmed &&
            seat != null &&
            seat.state == ClaudeSeatState.cancelling &&
            s.action == SeatAction.idle) {
          return MtScreen(
            title: l10n.seatCancelBtn,
            bottom: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                wide(
                  FilledButton(
                    onPressed: widget.onDone,
                    child: Text(l10n.cancelBackToPlans),
                  ),
                ),
                const SizedBox(height: 8),
                wide(
                  OutlinedButton(
                    onPressed: s.action == SeatAction.resuming
                        ? null
                        : () async {
                            await context.read<ClaudeSeatCubit>().resume();
                            if (context.mounted) widget.onDone();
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

        return MtScreen(
          title: l10n.seatCancelBtn,
          bottom: seat == null
              ? null
              : _step == 0
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    wide(
                      FilledButton(
                        onPressed: () => setState(() => _step = 1),
                        child: Text(l10n.cancelContinue),
                      ),
                    ),
                    const SizedBox(height: 8),
                    wide(
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.seatCancelKeepBtn),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    wide(
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.seatCancelKeepBtn),
                      ),
                    ),
                    const SizedBox(height: 8),
                    wide(
                      OutlinedButton(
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
            ),
            if (seat == null)
              const MtSkeleton(height: 160, radius: 14)
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.inkRaised,
                  borderRadius: context.mtShape.radiusLg,
                  border: Border.all(color: c.line),
                ),
                child: Column(
                  children: [
                    _line(
                      c,
                      Icons.check_rounded,
                      l10n.seatCancelKeeps(until),
                      false,
                    ),
                    _line(
                      c,
                      Icons.remove_rounded,
                      l10n.cancelNoMoreCharges,
                      false,
                    ),
                    _line(c, Icons.close_rounded, l10n.seatCancelRemoved, true),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _line(MtColors c, IconData icon, String text, bool alarm) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        MtHexDot(
          color: alarm ? c.accent : c.stateOff,
          size: 28,
          child: Icon(icon, size: 16, color: c.onAccent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: MtFontSize.base, color: c.text),
          ),
        ),
      ],
    ),
  );
}
