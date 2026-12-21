import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_seat_rows.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_tier_option.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_choose/claude_choose_ladder.dart';

/// Choose the first Claude account (mockup 08) or add another (mockup 09).
/// Every amount and day comes from the server's `first_charge` for the
/// espacio the new account goes to; nothing is computed here.
class ClaudeChooseScreen extends StatefulWidget {
  const ClaudeChooseScreen({this.onJoin, super.key});

  /// "Únete a Multitec" when the account is not a member's (R3-2).
  final VoidCallback? onJoin;

  @override
  State<ClaudeChooseScreen> createState() => _ClaudeChooseScreenState();
}

class _ClaudeChooseScreenState extends State<ClaudeChooseScreen> {
  ClaudeTier? _tier;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  void _pay(ClaudeTier tier) => context.read<ClaudeAccountsCubit>().add(tier);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = context.select(
      (ClaudeAccountsCubit c) => c.state.status.isLoading,
    );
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
            context.serverAllows(ServerFeature.seatRequest);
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
            ...claudeChooseLadder(
              context,
              c,
              tier,
              first,
              price,
              ws,
              adding: adding,
            ),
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
                    onPressed: busy ? null : () => _pay(tier),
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
          return _desktop(
            context,
            c,
            tier,
            can,
            price,
            first,
            ws,
            adding,
            busy: busy,
          );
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
    bool adding, {
    required bool busy,
  }) {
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
              ...claudeChooseLadder(
                context,
                c,
                tier,
                first,
                price,
                ws,
                adding: adding,
                top: 0,
              ),
              const SizedBox(height: 16),
              MtBtn(
                label: l10n.clContinueSeats,
                trailingIcon: Icons.open_in_new,
                large: true,
                expand: true,
                fillOnDesktop: true,
                onPressed: busy ? null : () => _pay(tier),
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
}
