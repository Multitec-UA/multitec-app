import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_state.dart';

/// The pending approvals of the board, or a line saying there are none.
class JuntaApprovalsCard extends StatelessWidget {
  const JuntaApprovalsCard({required this.state, super.key});

  final JuntaState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final c = context.mtColors;
    final l10n = context.l10n;
    return s.approvals.isEmpty
        ? MtBox(
            child: Row(
              children: [
                const MtHexIcon(Icons.check),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n.juntaNoPending,
                    style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                  ),
                ),
              ],
            ),
          )
        : MtBox(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < s.approvals.length; i++)
                  JuntaApprovalRow(
                    approval: s.approvals[i],
                    last: i == s.approvals.length - 1,
                    onReview: () => showApprovalReview(context, s.approvals[i]),
                  ),
              ],
            ),
          );
  }
}

/// One pending approval: initial, name, time since paying and "Revisar".
class JuntaApprovalRow extends StatelessWidget {
  const JuntaApprovalRow({
    required this.approval,
    required this.onReview,
    this.last = true,
    super.key,
  });

  final PendingApproval approval;
  final VoidCallback onReview;

  /// No hairline under the last row of the card.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final desktop = context.isDesktop;
    return Container(
      padding: EdgeInsets.symmetric(vertical: desktop ? 12 : 10),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          MtHexDot(
            color: c.accent,
            size: 44,
            child: Text(
              approval.firstName.characters.first.toUpperCase(),
              style: TextStyle(fontWeight: FontWeight.w700, color: c.onAccent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  approval.firstName,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                Text(
                  l10n.juntaPaidAgo(approval.paidHoursAgo, approval.hoursLeft),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    height: 1.35,
                    color: c.textDim,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (desktop)
            MtBtn(label: l10n.juntaReview, onPressed: onReview)
          else
            FilledButton(
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(88, 48)),
              ),
              onPressed: onReview,
              child: Text(l10n.juntaReview),
            ),
        ],
      ),
    );
  }
}

/// Approve or reject a pending member: a dialog on a desktop, a bottom
/// sheet on a phone.
void showApprovalReview(BuildContext context, PendingApproval a) {
  final l10n = context.l10n;
  final cubit = context.read<JuntaCubit>();
  if (context.isDesktop) {
    showMtSheet<void>(
      context,
      width: 560,
      builder: (ctx) => MtDialogBody(
        title: a.firstName,
        body: Text(l10n.juntaPaidAgo(a.paidHoursAgo, a.hoursLeft)),
        actions: [
          MtBtn(
            label: l10n.juntaApprove,
            onPressed: () {
              cubit.decide(a.id, approve: true);
              Navigator.of(ctx).pop();
            },
          ),
          MtBtn(
            label: l10n.juntaReject,
            kind: MtBtnKind.line,
            onPressed: () {
              cubit.decide(a.id, approve: false);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.firstName,
              style: TextStyle(
                fontSize: MtFontSize.lg,
                fontWeight: FontWeight.w700,
                color: ctx.mtColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.juntaPaidAgo(a.paidHoursAgo, a.hoursLeft),
              style: TextStyle(color: ctx.mtColors.textDim),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  cubit.decide(a.id, approve: true);
                  Navigator.of(ctx).pop();
                },
                child: Text(l10n.juntaApprove),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  cubit.decide(a.id, approve: false);
                  Navigator.of(ctx).pop();
                },
                child: Text(l10n.juntaReject),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
