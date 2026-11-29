import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/services/presentation/widgets/link_tile.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 15: how is the association. Aggregates, pending approvals, house
/// services and the board's links.
class JuntaScreen extends StatefulWidget {
  const JuntaScreen({this.clock = DateTime.now, super.key});

  final Clock clock;

  @override
  State<JuntaScreen> createState() => _JuntaScreenState();
}

class _JuntaScreenState extends State<JuntaScreen> {
  @override
  void initState() {
    super.initState();
    _loadIfBoard(context.read<SubscriptionsCubit>().state);
  }

  /// Only the board may read `/junta/*`: a visitor who types `/board` is
  /// sent to Planes, and must not fire three 403s on the way
  /// (R2-functional 10).
  void _loadIfBoard(SubscriptionsState subs) {
    final cubit = context.read<JuntaCubit>();
    final isBoard = subs.profile?.role.isBoard ?? false;
    if (isBoard && cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubscriptionsCubit, SubscriptionsState>(
      listenWhen: (a, b) => a.profile?.role.isBoard != b.profile?.role.isBoard,
      listener: (context, subs) => _loadIfBoard(subs),
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final cubit = context.read<JuntaCubit>();
    return BlocBuilder<JuntaCubit, JuntaState>(
      builder: (context, s) {
        final sum = s.summary;
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              MtPageTitle(l10n.juntaTitle, kicker: l10n.navBoard),
              if (sum == null)
                s.isError
                    ? MtEmptyState(
                        title: l10n.errorCardTitle,
                        body: l10n.errorCardBody,
                        icon: Icons.cloud_off_rounded,
                        actionLabel: l10n.retry,
                        onAction: cubit.load,
                      )
                    : const MtSkeleton(height: 120, radius: 14)
              else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.inkRaised,
                    borderRadius: context.mtShape.radiusXl,
                    border: Border.all(color: c.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Stat('${sum.membersCount}', l10n.juntaMembers),
                      _Stat('${sum.renewalsDue}', l10n.juntaRenewals),
                      _Stat(
                        '${sum.seatsUsed}',
                        l10n.juntaSeats(sum.seatsTotal),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                MtSectionHeader(
                  l10n.juntaApprovals,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Red only when something waits; a zero is not an alarm.
                      MtHexDot(
                        color: s.approvals.isEmpty ? c.stateOff : c.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${s.approvals.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: s.approvals.isEmpty ? c.textDim : c.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                if (s.approvals.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l10n.juntaNoApprovals,
                      style: TextStyle(color: c.textDim),
                    ),
                  ),
                for (final a in s.approvals) ...[
                  _ApprovalRow(
                    approval: a,
                    onReview: () => _review(context, a),
                  ),
                  Divider(height: 1, color: c.line),
                ],
                const SizedBox(height: 16),
                MtSectionHeader(l10n.juntaServices),
                for (final h in s.health) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            h.name,
                            style: TextStyle(
                              fontSize: MtFontSize.md,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                        MtStatusPill(
                          label: h.ok ? l10n.statusOk : l10n.statusFailed,
                          tone: h.ok ? MtTone.neutral : MtTone.alarm,
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.line),
                ],
                const SizedBox(height: 16),
                MtSectionHeader(l10n.juntaLinks),
                for (final l in s.links) ...[
                  LinkTile(link: l, onOpen: () => openExternal(context, l.url)),
                  Divider(height: 1, color: c.line),
                ],
                UpdatedAt(lastUpdated: s.lastUpdated, now: widget.clock()),
              ],
            ],
          ),
        );
      },
    );
  }

  void _review(BuildContext context, PendingApproval a) {
    final l10n = context.l10n;
    final cubit = context.read<JuntaCubit>();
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
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: MtFontSize.xl,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: MtFontSize.base,
              height: 1.3,
              color: c.textDim,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({required this.approval, required this.onReview});

  final PendingApproval approval;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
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
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                Text(
                  l10n.juntaPaidAgo(approval.paidHoursAgo, approval.hoursLeft),
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    height: 1.3,
                    color: c.textDim,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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
