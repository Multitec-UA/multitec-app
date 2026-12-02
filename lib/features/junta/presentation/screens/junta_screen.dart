import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/components/updated_at.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_state.dart';
import 'package:multitec_app/features/junta/presentation/widgets/junta/junta_approvals.dart';
import 'package:multitec_app/features/junta/presentation/widgets/junta/junta_cards.dart';
import 'package:multitec_app/features/junta/presentation/widgets/junta/junta_figures.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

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
    // The board data waits for the role. If the profile never loads, the
    // wait never ends: say so and retry the profile, which then loads the
    // board data (R4-design 5).
    final profileFailed = context.select<SubscriptionsCubit, bool>(
      (c) => c.state.isError && c.state.profile == null,
    );
    final retry = profileFailed
        ? context.read<SubscriptionsCubit>().load
        : cubit.load;
    return BlocBuilder<JuntaCubit, JuntaState>(
      builder: (context, s) {
        final sum = s.summary;
        final failed = s.isError || (profileFailed && sum == null);
        if (context.isDesktop) {
          return _desktop(context, s, failed: failed, retry: retry);
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              MtPageTitle(l10n.juntaTitle, kicker: l10n.navBoard),
              if (sum == null)
                failed
                    ? MtEmptyState(
                        title: l10n.errorCardTitle,
                        body: l10n.errorCardBody,
                        icon: Icons.cloud_off_rounded,
                        actionLabel: l10n.retry,
                        onAction: retry,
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
                      JuntaStat('${sum.membersCount}', l10n.juntaMembers),
                      JuntaStat('${sum.renewalsDue}', l10n.juntaRenewals),
                      JuntaStat(
                        '${sum.seatsUsed}',
                        l10n.juntaSeats(sum.seatsTotal),
                      ),
                    ],
                  ),
                ),
                MtSectionTitle(
                  l10n.juntaApprovals,
                  top: 24,
                  count: '${s.approvals.length}',
                ),
                JuntaApprovalsCard(state: s),
                if (s.health.isNotEmpty) ...[
                  MtSectionTitle(l10n.juntaServices),
                  JuntaHealthCard(state: s),
                ],
                if (s.links.isNotEmpty) ...[
                  MtSectionTitle(l10n.juntaLinks),
                  JuntaLinksCard(state: s),
                ],
                UpdatedAt(lastUpdated: s.lastUpdated, now: widget.clock()),
              ],
            ],
          ),
        );
      },
    );
  }

  /// Desktop (DESKTOP.md §7, mockup 05): three figure cards, then approvals
  /// and the house services left, the board's links right. Status words sit
  /// inside a card of the column width, next to their name (DK1-10).
  Widget _desktop(
    BuildContext context,
    JuntaState s, {
    required bool failed,
    required Future<void> Function() retry,
  }) {
    final l10n = context.l10n;
    final sum = s.summary;
    final head = MtPageHead(kicker: l10n.navBoard, title: l10n.juntaTitle);
    if (sum == null) {
      return MtDesktopPage(
        head: head,
        body: failed
            ? MtEmptyState(
                title: l10n.errorCardTitle,
                body: l10n.errorCardBody,
                icon: Icons.cloud_off_rounded,
                actionLabel: l10n.retry,
                onAction: retry,
              )
            : const MtSkeleton(height: 120, radius: 14),
      );
    }
    final figures = MtGrid(
      spans: const [4, 4, 4],
      equalHeight: true,
      children: [
        JuntaFigure(value: '${sum.membersCount}', label: l10n.juntaMembers),
        JuntaFigure(value: '${sum.renewalsDue}', label: l10n.juntaRenewals),
        // "50 / 150" over "cuentas de Claude en uso": the total once
        // (R4-design 3, R4-desktop 8).
        JuntaFigure(
          value: '${sum.seatsUsed}',
          of: sum.seatsTotal,
          label: l10n.juntaSeatsInUse,
        ),
      ],
    );
    final approvals = JuntaApprovalsCard(state: s);
    final health = JuntaHealthCard(state: s);
    final links = JuntaLinksCard(state: s);
    return MtDesktopPage(
      head: head,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          figures,
          const SizedBox(height: 32),
          MtGrid(
            spans: context.isDesktopWide ? const [7, 5] : const [6, 6],
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MtSectionTitle(l10n.juntaApprovals, top: 0),
                  approvals,
                  if (s.health.isNotEmpty) ...[
                    MtSectionTitle(l10n.juntaServices),
                    health,
                  ],
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MtSectionTitle(l10n.juntaLinks, top: 0),
                  if (s.links.isNotEmpty) links,
                ],
              ),
            ],
          ),
        ],
      ),
      footer: UpdatedAt(lastUpdated: s.lastUpdated, now: widget.clock()),
    );
  }
}
