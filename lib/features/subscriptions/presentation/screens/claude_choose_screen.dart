import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Choose the first Claude account (mockup 08) or add another (mockup 09).
/// Every amount and day comes from the server's `first_charge` for the
/// espacio the new account goes to; nothing is computed here.
class ClaudeChooseScreen extends StatefulWidget {
  const ClaudeChooseScreen({this.repository, this.onJoin, super.key});

  final SubscriptionsRepository? repository;

  /// "Únete a Multitec" when the account is not a member's (R3-2).
  final VoidCallback? onJoin;

  @override
  State<ClaudeChooseScreen> createState() => _ClaudeChooseScreenState();
}

class _ClaudeChooseScreenState extends State<ClaudeChooseScreen> {
  ClaudeTier? _tier;
  bool _busy = false;

  SubscriptionsRepository get _repo =>
      widget.repository ?? locator<SubscriptionsRepository>();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  Future<void> _pay(ClaudeTier tier) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final r = await _repo.addClaudeAccount(tier);
    if (!mounted) return;
    setState(() => _busy = false);
    final messenger = ScaffoldMessenger.of(context);
    final uri = r.tryGetSuccess();
    if (uri == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(r.tryGetError().toLocalizedMessage(context))),
      );
      return;
    }
    await openExternal(context, uri);
    messenger.showSnackBar(SnackBar(content: Text(l10n.clCheckoutOpened)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
      builder: (context, state) {
        final c = state.claude;
        if (c == null) {
          return MtScreen(
            title: l10n.clScreenTitle,
            children: [
              if (state.claudeMissing)
                MtEmptyState(
                  title: l10n.errorCardTitle,
                  body: l10n.errorCardBody,
                  icon: Icons.cloud_off_rounded,
                  actionLabel: l10n.retry,
                  onAction: context.read<SubscriptionsCubit>().load,
                )
              else
                const MtSkeleton(height: 200),
            ],
          );
        }
        final adding = !c.isEmpty;
        final tier =
            _tier ?? (adding ? ClaudeTier.standard : ClaudeTier.premium);
        final ws = c.nextWorkspace;
        final first = c.firstCharge[tier];
        final price = c.tiers[tier]?.priceCents;
        final can =
            c.canAdd &&
            ws != null &&
            first != null &&
            (c.tiers[tier]?.available ?? false) &&
            serverAllows(ServerFeature.seatRequest);
        final children = <Widget>[
          MtPageTitle(
            adding ? l10n.clAddTitle : l10n.clChooseTitle,
            kicker: l10n.clKicker,
          ),
          if (c.canAdd)
            Transform.translate(
              offset: const Offset(0, -8),
              child: Text(
                adding && ws != null && ws.chargeDay != null
                    ? l10n.clAddLede(ws.name, '${ws.chargeDay}')
                    : l10n.clChooseLede,
                style: TextStyle(
                  fontSize: MtFontSize.sm,
                  height: 1.5,
                  color: context.mtColors.textDim,
                ),
              ),
            ),
          const SizedBox(height: 8),
          if (adding) ...[
            MtBox(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < c.accounts.length; i++)
                    MtSeatRow(account: c.accounts[i], first: i == 0),
                ],
              ),
            ),
            // Blocked: no heading that promises a choice with nothing to
            // choose under it; the note follows the accounts (R5-design 1).
            if (c.canAdd)
              MtSectionTitle(l10n.clNewType)
            else
              const SizedBox(height: 24),
          ] else
            const SizedBox(height: 16),
          if (!c.canAdd)
            MtInfo(
              // Nobody "adds" a first account (R2-6).
              lead: adding ? l10n.clCannotAdd : l10n.clCannotChoose,
              text: claudeAddBlockedNote(context, c) ?? '',
            ),
          // Blocked: the note (and "Únete" for a visitor), never the plan
          // cards; they would offer a choice with no button (R4-functional 2).
          if (!c.canAdd) ...[
            if (c.addBlocked == ClaudeAddBlocked.notMember &&
                widget.onJoin != null) ...[
              const SizedBox(height: 16),
              MtBtn(
                label: l10n.feeActJoin,
                large: true,
                expand: true,
                onPressed: widget.onJoin,
              ),
            ],
          ] else
            for (final t in const [ClaudeTier.standard, ClaudeTier.premium])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MtTierOption(
                  tier: t,
                  selected: t == tier,
                  offer: c.tiers[t],
                  firstCharge: c.firstCharge[t],
                  showToday: adding,
                  onTap: () => setState(() => _tier = t),
                ),
              ),
          if (can && price != null)
            ..._ladder(context, c, tier, first, price, ws, adding),
        ];
        final bottom = can
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // claude-seats takes the type on its own page, so the
                  // button says where it goes and the note says the member
                  // picks the type there again (R2-functional 6).
                  MtBtn(
                    label: l10n.clContinueSeats,
                    trailingIcon: Icons.open_in_new,
                    large: true,
                    expand: true,
                    onPressed: _busy ? null : () => _pay(tier),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    adding
                        ? l10n.clSeatsNoteAdd(
                            context.tierWord(tier),
                            context.money(first.amountCents),
                            context.tierWord(c.accounts.first.tier),
                          )
                        : l10n.clSeatsNote(
                            context.tierWord(tier),
                            context.money(first.amountCents),
                          ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      color: context.mtColors.textDim,
                    ),
                  ),
                ],
              )
            : null;
        if (context.isDesktop) {
          return _desktop(context, c, tier, can, price, first, ws, adding);
        }
        return MtScreen(
          title: l10n.clScreenTitle,
          bottom: bottom,
          children: children,
        );
      },
    );
  }

  /// Desktop (DESKTOP.md §7, mockup 07): the full 1128 column; the account
  /// types on the left (side by side from 1440), what you pay on the right,
  /// sticky, with the pay button inside it.
  Widget _desktop(
    BuildContext context,
    ClaudeAccounts c,
    ClaudeTier tier,
    bool can,
    int? price,
    ClaudeFirstCharge? first,
    ClaudeWorkspace? ws,
    bool adding,
  ) {
    final l10n = context.l10n;
    final dim = TextStyle(
      fontSize: MtFontSize.sm,
      height: 1.45,
      color: context.mtColors.textDim,
    );
    final tiers = [
      for (final t in const [ClaudeTier.standard, ClaudeTier.premium])
        MtTierOption(
          tier: t,
          selected: t == tier,
          offer: c.tiers[t],
          firstCharge: c.firstCharge[t],
          showToday: adding,
          onTap: () => setState(() => _tier = t),
        ),
    ];
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (adding) ...[
          MtSectionTitle(l10n.clAccountsSection('${c.count}'), top: 0),
          MtBox(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < c.accounts.length; i++)
                  MtSeatRow(account: c.accounts[i], first: i == 0),
              ],
            ),
          ),
        ],
        if (c.canAdd)
          MtSectionTitle(l10n.clNewType, top: adding ? 32 : 0)
        else if (adding)
          const SizedBox(height: 24),
        if (!c.canAdd)
          MtInfo(
            lead: adding ? l10n.clCannotAdd : l10n.clCannotChoose,
            text: claudeAddBlockedNote(context, c) ?? '',
          ),
        if (!c.canAdd &&
            c.addBlocked == ClaudeAddBlocked.notMember &&
            widget.onJoin != null) ...[
          const SizedBox(height: 16),
          MtBtn(label: l10n.feeActJoin, large: true, onPressed: widget.onJoin),
        ] else if (!c.canAdd)
          const SizedBox.shrink()
        else if (context.isDesktopWide)
          MtGrid(spans: const [6, 6], children: tiers)
        else ...[
          tiers[0],
          const SizedBox(height: 12),
          tiers[1],
        ],
      ],
    );
    final summary = can && price != null && first != null && ws != null;
    final right = !summary
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._ladder(context, c, tier, first, price, ws, adding, top: 0),
              const SizedBox(height: 16),
              MtBtn(
                label: l10n.clContinueSeats,
                trailingIcon: Icons.open_in_new,
                large: true,
                expand: true,
                fillOnDesktop: true,
                onPressed: _busy ? null : () => _pay(tier),
              ),
              const SizedBox(height: 8),
              Text(
                adding
                    ? l10n.clSeatsNoteAdd(
                        context.tierWord(tier),
                        context.money(first.amountCents),
                        context.tierWord(c.accounts.first.tier),
                      )
                    : l10n.clSeatsNote(
                        context.tierWord(tier),
                        context.money(first.amountCents),
                      ),
                style: dim,
              ),
            ],
          );
    final ledeText = c.canAdd
        ? (adding && ws != null && ws.chargeDay != null
              ? l10n.clAddLede(ws.name, '${ws.chargeDay}')
              : l10n.clChooseLede)
        : null;
    return MtScreen(
      title: adding ? l10n.clAddTitle : l10n.clChooseTitle,
      barTitle: l10n.clScreenTitle,
      kicker: l10n.clKicker,
      lede: ledeText,
      // No summary card (nothing to pay): the reading column, not the left
      // 7 columns of a 1128 one with the right side empty.
      width: summary ? MtPageWidth.content : MtPageWidth.reading,
      children: [
        if (summary)
          MtGrid(
            spans: const [7, 5],
            sticky: const {1},
            children: [left, right],
          )
        else
          left,
      ],
    );
  }

  List<Widget> _ladder(
    BuildContext context,
    ClaudeAccounts c,
    ClaudeTier tier,
    ClaudeFirstCharge first,
    int price,
    ClaudeWorkspace ws,
    bool adding, {
    double top = 32,
  }) {
    final l10n = context.l10n;
    final lastDay = first.anchor.subtract(const Duration(days: 1));
    final from = first.anchor.subtract(Duration(days: first.days));
    final range = (context.dayMonth(from), context.dayMonth(lastDay));
    final day = '${ws.chargeDay ?? first.anchor.day}';
    final today = first.freeStart
        ? l10n.clFreeUntil(context.dayMonth(lastDay))
        : context.money(first.amountCents);
    if (!adding) {
      return [
        MtSectionTitle(l10n.clWhatYouPay, top: top),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              MtLadderRow(
                label: l10n.clTodayRange(range.$1, range.$2),
                value: today,
                big: true,
                wordValue: first.freeStart,
              ),
              MtLadderRow(
                label: l10n.clAfterEvery(day, ws.name),
                value: context.money(price),
              ),
              MtLadderRow(
                label: l10n.clCancelRow,
                value: l10n.clCancelAnytime,
                wordValue: true,
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (c.capacityFree != null)
          Text(
            l10n.clSetupNote('${c.capacityFree}'),
            style: TextStyle(
              fontSize: MtFontSize.sm,
              color: context.mtColors.textDim,
            ),
          ),
      ];
    }
    final now = c.monthTotalCents;
    final days = c.charging.map((a) => a.workspace.chargeDay).toSet();
    return [
      MtSectionTitle(l10n.clYourTotal, top: top),
      MtBox(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            MtLadderRow(
              label: days.length == 1 && days.first != null
                  ? l10n.clNowOnDay('${days.first}')
                  : l10n.clNowTotal,
              value: context.money(now),
            ),
            MtLadderRow(
              label: l10n.clWithNew,
              value: context.money(now + price),
              big: true,
            ),
            MtLadderRow(
              label: l10n.clTodayOnlyNew(range.$1, range.$2),
              value: today,
              wordValue: first.freeStart,
            ),
            MtLadderRow(
              label: l10n.clAfterNew(day),
              value: context.money(price),
              last: true,
            ),
          ],
        ),
      ),
      MtSectionTitle(l10n.clBefore),
      MtBox(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            MtListRow(
              leading: const MtHexIcon(Icons.mail),
              title: l10n.clB1Title,
              subtitle: l10n.clB1Sub,
              trail: MtRowTrail.none,
            ),
            MtListRow(
              leading: const MtHexIcon(Icons.warning_rounded),
              title: l10n.clB2Title,
              subtitle: l10n.clB2Sub,
              trail: MtRowTrail.none,
            ),
            MtListRow(
              leading: const MtHexIcon(Icons.swap_horiz),
              title: l10n.clB3Title,
              subtitle: l10n.clB3Sub,
              trail: MtRowTrail.none,
              last: true,
            ),
          ],
        ),
      ),
    ];
  }
}
