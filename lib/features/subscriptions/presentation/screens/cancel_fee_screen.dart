import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/in_stripe_done.dart';

String benefitLabel(BuildContext context, MembershipBenefit b) {
  final l = context.l10n;
  return switch (b) {
    MembershipBenefit.memberAccess => l.subBenefitMemberAccess,
    MembershipBenefit.workspaceAccount => l.subBenefitWorkspace,
    MembershipBenefit.driveFiles => l.subBenefitDrive,
    MembershipBenefit.events => l.subBenefitEvents,
    MembershipBenefit.claudeSeat => l.subBenefitClaudeSeat,
  };
}

/// Mockups 06, 06b, 06c: cancel the fee in two steps, then the result.
class CancelFeeScreen extends StatefulWidget {
  const CancelFeeScreen({
    required this.onDone,
    this.initialStep = 0,
    this.autoConfirm = false,
    super.key,
  });

  /// Demo only (`?step=2`): open on the second step.
  final int initialStep;

  /// Demo only (`?step=done`): confirm as soon as the preview is ready.
  final bool autoConfirm;

  /// Back to Planes once the member has seen the result.
  final VoidCallback onDone;

  @override
  State<CancelFeeScreen> createState() => _CancelFeeScreenState();
}

class _CancelFeeScreenState extends State<CancelFeeScreen> {
  late int _step = widget.initialStep;
  int? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocConsumer<CancellationCubit, CancellationState>(
      listenWhen: (a, b) => a.phase != b.phase,
      listener: (context, s) {
        if ((s.phase == CancellationPhase.redirect ||
                s.phase == CancellationPhase.resumeRedirect) &&
            s.portalUrl != null) {
          openExternal(context, s.portalUrl!);
        }
        if (s.phase == CancellationPhase.ready && widget.autoConfirm) {
          context.read<CancellationCubit>().confirm();
        }
        if (s.phase == CancellationPhase.done) {
          context.read<SubscriptionsCubit>().refresh();
        }
        if (s.phase == CancellationPhase.resumed) {
          context.read<SubscriptionsCubit>().refresh();
          widget.onDone();
        }
      },
      builder: (context, s) {
        final preview = s.preview;
        // The server could not make the change: the member finishes it in
        // Stripe, and this screen says so.
        if ((s.phase == CancellationPhase.redirect ||
                s.phase == CancellationPhase.resumeRedirect) &&
            s.portalUrl != null) {
          return InStripeDone(
            title: l10n.feeCancelBtn,
            body: s.phase == CancellationPhase.redirect
                ? l10n.inStripeCancelFeeBody
                : l10n.inStripeResumeFeeBody,
            url: s.portalUrl!,
            onDone: widget.onDone,
          );
        }
        final finished =
            s.phase == CancellationPhase.done ||
            s.phase == CancellationPhase.resuming ||
            s.phase == CancellationPhase.resumed;
        if (finished && preview != null) {
          return _done(context, preview, s.phase);
        }
        final reasons = [
          l10n.cancelReasonLeave,
          l10n.cancelReasonUse,
          l10n.cancelReasonOther,
        ];
        final until = preview == null
            ? ''
            : MtFormat.date(context, preview.accessUntil);
        return MtScreen(
          title: l10n.feeCancelBtn,
          bottom: preview == null
              ? null
              : _step == 0
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _wide(
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.cancelKeep),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _wide(
                      OutlinedButton(
                        onPressed: () => setState(() => _step = 1),
                        child: Text(l10n.cancelContinue),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _wide(
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.cancelKeep),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _wide(
                      OutlinedButton(
                        onPressed: s.phase == CancellationPhase.cancelling
                            ? null
                            : context.read<CancellationCubit>().confirm,
                        child: Text(l10n.cancelConfirm),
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
              _step == 0 ? l10n.cancelHeading : l10n.cancelConfirmHeading,
            ),
            if (preview == null)
              // A visitor has no fee to cancel: say so, not "could not
              // load" (R2-functional 10).
              s.phase == CancellationPhase.failure &&
                      (s.failure?.code?.endsWith(':not_member') ?? false)
                  ? MtEmptyState(
                      title: l10n.subStateNotMember,
                      body: l10n.subNotMemberSentence,
                    )
                  : s.phase == CancellationPhase.failure
                  ? MtEmptyState(
                      title: l10n.errorCardTitle,
                      body: l10n.errorCardBody,
                      actionLabel: l10n.retry,
                      onAction: context.read<CancellationCubit>().loadPreview,
                    )
                  : const MtSkeleton(height: 200, radius: 14)
            else if (_step == 0) ...[
              _Group(
                title: l10n.cancelHeadingKeeps,
                icon: Icons.check_rounded,
                items: [
                  l10n.cancelKeepsUntil(until),
                  l10n.cancelNoMoreCharges,
                  l10n.cancelAccountCloses,
                ],
              ),
              _Group(
                title: l10n.cancelUnaffectedTitle,
                icon: Icons.remove_rounded,
                items: [
                  l10n.cancelNoRefund,
                  if (preview.unaffected.isNotEmpty) l10n.cancelClaudeSeparate,
                  l10n.cancelCanReturn,
                ],
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: c.inkRaised,
                  borderRadius: context.mtShape.radiusXl,
                  border: Border.all(color: c.line),
                ),
                child: Column(
                  children: [
                    _Row(l10n.cancelRowUntil, until),
                    _Row(l10n.cancelRowFuture, l10n.cancelRowNone, last: true),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              MtSectionHeader(l10n.cancelReasonHeader),
              const SizedBox(height: 8),
              for (var i = 0; i < reasons.length; i++) ...[
                _ReasonTile(
                  label: reasons[i],
                  selected: _reason == i,
                  onTap: () {
                    setState(() => _reason = _reason == i ? null : i);
                    context.read<CancellationCubit>().reason = _reason == null
                        ? null
                        : CancelReason.values[_reason!];
                  },
                ),
                const SizedBox(height: 8),
              ],
              Text(
                l10n.cancelReasonNote,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.4,
                  color: c.textDim,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

  Widget _done(
    BuildContext context,
    CancellationPreview preview,
    CancellationPhase phase,
  ) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return MtScreen(
      title: l10n.feeCancelBtn,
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
              onPressed: phase == CancellationPhase.resuming
                  ? null
                  : context.read<CancellationCubit>().resume,
              child: Text(l10n.cancelReactivate),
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
          l10n.cancelDoneTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.lg,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.cancelDoneBody(MtFormat.date(context, preview.accessUntil)),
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
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: MtFontSize.md, color: c.textDim),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: MtFontSize.md,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.icon, required this.items});

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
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
              title,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 8),
            for (final i in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    MtHexDot(
                      color: c.stateOff,
                      size: 24,
                      child: Icon(icon, size: 15, color: c.onAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(i, style: TextStyle(color: c.text)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: context.mtShape.radiusLg,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: c.inkRaised,
            borderRadius: context.mtShape.radiusLg,
            border: Border.all(
              color: selected ? c.accent : c.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              MtHexDot(
                color: selected ? c.accent : c.stateOff,
                size: 28,
                outlined: !selected,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: MtFontSize.md, color: c.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
