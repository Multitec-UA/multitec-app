import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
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
    final c = context.mtColors;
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
        _Figure(value: '${sum.membersCount}', label: l10n.juntaMembers),
        _Figure(value: '${sum.renewalsDue}', label: l10n.juntaRenewals),
        // "50 / 150" over "cuentas de Claude en uso": the total once
        // (R4-design 3, R4-desktop 8).
        _Figure(
          value: '${sum.seatsUsed}',
          of: sum.seatsTotal,
          label: l10n.juntaSeatsInUse,
        ),
      ],
    );
    final approvals = s.approvals.isEmpty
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
                  _ApprovalRow(
                    approval: s.approvals[i],
                    last: i == s.approvals.length - 1,
                    onReview: () => _review(context, s.approvals[i]),
                  ),
              ],
            ),
          );
    final health = MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < s.health.length; i++)
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: i == s.health.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.health[i].name,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  MtStatusWord(
                    s.health[i].ok ? l10n.statusOk : l10n.statusFailed,
                    kind: s.health[i].ok ? MtStatusKind.ok : MtStatusKind.warn,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    final links = MtBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < s.links.length; i++)
            MtListRow(
              leading: MtHexIcon(linkIcon(s.links[i])),
              // The app's names, as in Servicios and the phone Junta: one
              // link never has two names (R4-design 2).
              title: linkTexts(context, s.links[i]).$1,
              subtitle: linkTexts(context, s.links[i]).$2,
              trail: MtRowTrail.external,
              oneLine: true,
              last: i == s.links.length - 1,
              onTap: () => openExternal(context, s.links[i].url),
            ),
        ],
      ),
    );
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

  void _review(BuildContext context, PendingApproval a) {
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
}

/// A figure card of the board (desktop): Martian Mono 34, label 13; with
/// [of], "/ 150" after the number and a bar of the share in use.
class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.of});

  final String value;
  final String label;
  final int? of;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final used = int.tryParse(value) ?? 0;
    final total = of;
    return MtBox(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              children: [
                if (total != null)
                  TextSpan(
                    text: ' / $total',
                    style: mtMono(c.textDim, MtFontSize.md),
                  ),
              ],
            ),
            style: mtMono(c.text, MtFontSize.xl),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          ),
          if (total != null && total > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 8,
                // stretch: a ColoredBox with no child takes the smallest
                // height it is allowed, so under the Row's loose height the
                // bar was 0 px and never painted (R4-desktop 8).
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: used.clamp(0, total),
                      child: ColoredBox(color: c.accent),
                    ),
                    Expanded(
                      flex: (total - used).clamp(0, total),
                      // Dark: Gris 4 itself, as in mockup 05 (2.09 : 1);
                      // sunkenFill read as a faint smudge (R6-desktop 3).
                      child: ColoredBox(
                        color:
                            Theme.of(context).brightness == Brightness.dark
                            ? MtPalette.gris4
                            : c.sunkenFill,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
  const _ApprovalRow({
    required this.approval,
    required this.onReview,
    this.last = true,
  });

  final PendingApproval approval;
  final VoidCallback onReview;

  /// Desktop card: no hairline under the last row.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final desktop = context.isDesktop;
    return Container(
      padding: EdgeInsets.symmetric(vertical: desktop ? 12 : 10),
      decoration: BoxDecoration(
        border: !desktop || last
            ? null
            : Border(bottom: BorderSide(color: c.line)),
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
