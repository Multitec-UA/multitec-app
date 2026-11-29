import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Manage every Claude account (mockups 07 and 07b): one card per account
/// with its espacio, day and its own actions. Nothing here depends on data
/// loaded elsewhere: an action the server refuses answers with its error.
class ClaudeManageScreen extends StatefulWidget {
  const ClaudeManageScreen({
    required this.onAdd,
    required this.onChoose,
    this.onJoin,
    this.repository,
    super.key,
  });

  final VoidCallback onAdd;
  final VoidCallback onChoose;

  /// "Únete a Multitec" for a visitor (R3-2).
  final VoidCallback? onJoin;
  final SubscriptionsRepository? repository;

  @override
  State<ClaudeManageScreen> createState() => _ClaudeManageScreenState();
}

class _ClaudeManageScreenState extends State<ClaudeManageScreen> {
  /// The account whose action is running; its buttons are off meanwhile.
  String? _busy;

  SubscriptionsRepository get _repo =>
      widget.repository ?? locator<SubscriptionsRepository>();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  Future<void> _portal(ClaudeAccount a) async {
    setState(() => _busy = a.id);
    final r = await _repo.claudeAccountPortal(a.id);
    if (!mounted) return;
    setState(() => _busy = null);
    r.when(
      (uri) => openExternal(context, uri),
      (f) => _error(f.toLocalizedMessage(context)),
    );
  }

  Future<void> _cancel(ClaudeAccount a) async {
    final l10n = context.l10n;
    final name = context.tierName(a.tier);
    final until = a.nextChargeDate?.subtract(const Duration(days: 1));
    final body = until == null
        ? l10n.clCancelConfirmBodyNoDate
        : l10n.clCancelConfirmBody(MtFormat.date(context, until));
    // Desktop: the v2 dialog, the safe choice as a line button and the
    // cancel as a danger one, right-aligned (DK1-11).
    final ok = context.isDesktop
        ? await showMtConfirm(
            context,
            title: l10n.clCancelConfirmTitle(name),
            body: body,
            confirm: l10n.clCancelThis,
            cancel: l10n.clKeep,
            destructive: true,
          )
        : await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.clCancelConfirmTitle(name)),
              content: Text(
                until == null
                    ? l10n.clCancelConfirmBodyNoDate
                    : l10n.clCancelConfirmBody(MtFormat.date(ctx, until)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.clKeep),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(l10n.clCancelThis),
                ),
              ],
            ),
          );
    if (ok != true || !mounted) return;
    setState(() => _busy = a.id);
    final r = await _repo.cancelClaudeAccount(a.id);
    if (!mounted) return;
    setState(() => _busy = null);
    r.when((redirect) async {
      if (redirect != null) {
        await openExternal(context, redirect);
      } else {
        _info(
          until == null
              ? l10n.clCancelledSnackNoDate
              : l10n.clCancelledSnack(MtFormat.date(context, until)),
        );
      }
      if (mounted) await context.read<SubscriptionsCubit>().load();
    }, (f) => _error(f.toLocalizedMessage(context)));
  }

  Future<void> _resume(ClaudeAccount a) async {
    final l10n = context.l10n;
    setState(() => _busy = a.id);
    final r = await _repo.resumeClaudeAccount(a.id);
    if (!mounted) return;
    setState(() => _busy = null);
    r.when((redirect) async {
      if (redirect != null) {
        await openExternal(context, redirect);
      } else {
        _info(l10n.clResumedSnack);
      }
      if (mounted) await context.read<SubscriptionsCubit>().load();
    }, (f) => _error(f.toLocalizedMessage(context)));
  }

  void _info(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _error(String m) => _info(m);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SubscriptionsCubit>();
    return BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
      builder: (context, state) {
        final c = state.claude;
        final children = <Widget>[];
        if (c == null) {
          children.add(
            state.claudeMissing
                ? MtEmptyState(
                    title: l10n.errorCardTitle,
                    body: l10n.errorCardBody,
                    icon: Icons.cloud_off_rounded,
                    actionLabel: l10n.retry,
                    onAction: cubit.load,
                  )
                : const MtSkeleton(height: 160),
          );
        } else if (c.isEmpty) {
          children.add(
            ClaudeBand(
              claude: c,
              nav: ClaudeNav(
                manage: () {},
                choose: widget.onChoose,
                add: widget.onAdd,
                portal: (_) {},
                join: widget.onJoin,
              ),
              isMember: state.profile?.role.isMember ?? true,
            ),
          );
        } else {
          children.addAll(_accounts(context, c));
        }
        return MtScreen(
          title: l10n.clScreenTitle,
          onRefresh: cubit.load,
          children: children,
        );
      },
    );
  }

  List<Widget> _accounts(BuildContext context, ClaudeAccounts c) {
    final l10n = context.l10n;
    final one = c.count == 1;
    final summary = claudeSummary(context, c);
    final note = [
      if (one) l10n.clManageNoteOne else l10n.clManageNoteMany,
      context.claudeNextLine(c),
    ].where((s) => s.isNotEmpty).join(' ');
    final addNote = claudeAddBlockedNote(context, c);
    return [
      MtBandSurface(
        child: Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MtBandKicker(),
              MtBandTitle(l10n.clCountTitle(c.count)),
              if (summary.isNotEmpty)
                Text(
                  summary,
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    color: context.mtColors.textDim,
                  ),
                ),
              const SizedBox(height: 12),
              MtMonthTotal(cents: c.monthTotalCents, note: note),
            ],
          ),
        ),
      ),
      MtSectionTitle(
        one ? l10n.clAccountSection : l10n.clAccountsSection('${c.count}'),
      ),
      // Desktop with two accounts: side by side (DESKTOP.md §7).
      if (context.isDesktop && c.accounts.length == 2) ...[
        MtGrid(
          spans: const [6, 6],
          children: [
            for (final a in c.accounts)
              _AccountCard(
                account: a,
                busy: _busy == a.id,
                onPortal: () => _portal(a),
                onCancel: () => _cancel(a),
                onResume: () => _resume(a),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ] else
        for (final a in c.accounts) ...[
          _AccountCard(
            account: a,
            busy: _busy == a.id,
            onPortal: () => _portal(a),
            onCancel: () => _cancel(a),
            onResume: () => _resume(a),
          ),
          const SizedBox(height: 12),
        ],
      _AddCard(
        claude: c,
        blockedNote: addNote,
        onAdd: c.canAdd && serverAllows(ServerFeature.seatRequest)
            ? widget.onAdd
            : null,
      ),
      const SizedBox(height: 12),
      MtInfo(lead: l10n.clInfoSeparateLead, text: l10n.clInfoSeparateText),
      // Upgrade advice only for someone who holds an Estándar (audit D2 N1).
      if (c.hasStandard) ...[
        const SizedBox(height: 12),
        MtInfo(lead: l10n.clInfoUpgradeLead, text: l10n.clInfoUpgradeText),
      ],
    ];
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.busy,
    required this.onPortal,
    required this.onCancel,
    required this.onResume,
  });

  final ClaudeAccount account;
  final bool busy;
  final VoidCallback onPortal;
  final VoidCallback onCancel;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final a = account;
    final ws = a.workspace;
    final status = switch (a.state) {
      ClaudeAccountState.active => MtStatusWord(l10n.clStateActive),
      ClaudeAccountState.requested => MtStatusWord(l10n.clStateRequested),
      ClaudeAccountState.pastDue => MtStatusWord(
        l10n.clStateFailed,
        kind: MtStatusKind.warn,
      ),
      ClaudeAccountState.cancelling => MtStatusWord(
        a.accessUntil == null
            ? l10n.clNoCharges
            : l10n.clStateEndsOn(context.dayMonth(a.accessUntil!)),
        kind: MtStatusKind.off,
      ),
    };
    final rows = <MtLadderRow>[
      if (a.priceCents != null)
        MtLadderRow(
          label: l10n.clPrice,
          value: context.money(a.priceCents!, a.currency),
        ),
      if (a.isPastDue && a.amountDueCents != null)
        MtLadderRow(
          label: l10n.clAmountDue,
          value: context.money(a.amountDueCents!, a.currency),
        ),
      if (a.isCancelling && a.accessUntil != null)
        MtLadderRow(
          label: l10n.clLastDay,
          value: MtFormat.date(context, a.accessUntil!),
          wordValue: true,
        ),
      if (a.state == ClaudeAccountState.requested)
        MtLadderRow(
          label: l10n.clSetup,
          value: l10n.clSetupValue,
          wordValue: true,
        ),
      MtLadderRow(
        label: l10n.clNextCharge,
        value: a.nextChargeDate == null
            ? l10n.clNone
            : MtFormat.date(context, a.nextChargeDate!),
        wordValue: true,
      ),
      if (a.cardLast4 != null && !a.isCancelling)
        MtLadderRow(
          label: l10n.clCard,
          value: '•••• ${a.cardLast4}',
          wordValue: true,
        ),
    ];
    final portalOk = serverAllows(ServerFeature.seatPortal);
    final cancelOk = serverAllows(ServerFeature.seatCancel);
    final resumeOk = serverAllows(ServerFeature.seatResume);
    return MtBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MtTierBadge(a.tier),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tierName(a.tier),
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    Text(
                      ws.chargeDay == null
                          ? l10n.clCardWorkspaceNoDay(ws.name)
                          : l10n.clCardWorkspace(ws.name, '${ws.chargeDay}'),
                      style: TextStyle(
                        fontSize: MtFontSize.sm,
                        color: c.textDim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    status,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++)
            MtLadderRow(
              label: rows[i].label,
              value: rows[i].value,
              wordValue: rows[i].wordValue,
              last: i == rows.length - 1,
            ),
          if (a.state == ClaudeAccountState.requested) ...[
            const SizedBox(height: 12),
            MtInfo(lead: l10n.clInviteLead, text: l10n.clInviteText),
          ],
          const SizedBox(height: 12),
          if (a.isCancelling)
            Row(
              children: [
                if (resumeOk && a.canResume)
                  _grow(
                    context,
                    child: MtBtn(
                      label: l10n.clResume,
                      onPressed: busy ? null : onResume,
                      expand: true,
                    ),
                  ),
                if (resumeOk && a.canResume && portalOk)
                  const SizedBox(width: 8),
                if (portalOk)
                  _grow(
                    context,
                    child: MtBtn(
                      label: l10n.clReceipts,
                      kind: MtBtnKind.line,
                      trailingIcon: Icons.open_in_new,
                      onPressed: busy ? null : onPortal,
                      expand: true,
                    ),
                  ),
              ],
            )
          else ...[
            if (portalOk)
              MtBtn(
                label: a.isPastDue ? l10n.clChangeCard : l10n.clCardReceipts,
                kind: a.isPastDue ? MtBtnKind.filled : MtBtnKind.line,
                trailingIcon: Icons.open_in_new,
                onPressed: busy ? null : onPortal,
                expand: true,
              ),
            if (cancelOk && a.canCancel) ...[
              const SizedBox(height: 8),
              MtBtn(
                label: l10n.clCancelThis,
                kind: MtBtnKind.ghost,
                onPressed: busy ? null : onCancel,
                expand: true,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// "Añadir otra cuenta": a row with a + hexagon while there is room; the
/// reason, dimmed, when there is none.
class _AddCard extends StatelessWidget {
  const _AddCard({
    required this.claude,
    required this.blockedNote,
    required this.onAdd,
  });

  final ClaudeAccounts claude;
  final String? blockedNote;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final std = claude.tiers[ClaudeTier.standard]?.priceCents;
    final prem = claude.tiers[ClaudeTier.premium]?.priceCents;
    final sub = onAdd != null
        ? (std != null && prem != null
              ? l10n.clAddAnotherSub(
                  context.moneyShort(std),
                  context.moneyShort(prem),
                )
              : null)
        : blockedNote;
    final dim = onAdd == null;
    return MtBox(
      dashed: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: MtListRow(
        leading: Container(
          width: 40,
          height: 44,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            shape: MtHexagon(side: BorderSide(color: c.line, width: 2)),
          ),
          child: Icon(Icons.add, size: 20, color: dim ? c.textDim : c.accent),
        ),
        title: l10n.clAddAnother,
        subtitle: sub,
        trail: dim ? MtRowTrail.none : MtRowTrail.inApp,
        onTap: onAdd,
        last: true,
      ),
    );
  }
}

/// Phone: the button fills its share of the row. Desktop: its own width
/// (DK1-7).
Widget _grow(BuildContext context, {required Widget child}) =>
    context.isDesktop ? child : Expanded(child: child);
