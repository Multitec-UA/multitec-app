import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/seat_pricing.dart';

/// Mockup 09: choose a tier, see what is paid today, ask for the seat.
class SeatRequestScreen extends StatelessWidget {
  const SeatRequestScreen({this.clock = DateTime.now, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocConsumer<ClaudeSeatCubit, ClaudeSeatViewState>(
      listenWhen: (a, b) => a.redirectUrl != b.redirectUrl,
      listener: (context, s) {
        if (s.redirectUrl != null) openExternal(context, s.redirectUrl!);
      },
      builder: (context, s) {
        final cubit = context.read<ClaudeSeatCubit>();
        final now = clock();
        final tierCents = kTierMonthlyCents[s.selectedTier];
        final quote = tierCents == null
            ? null
            : SeatQuote.compute(now, tierCents);
        final tierName = s.selectedTier == ClaudeTier.premium
            ? l10n.seatTierPremium
            : l10n.seatTierStandard;
        final cap = s.seat?.capacity;
        final canPay =
            quote != null &&
            cap != null &&
            !cap.isFull &&
            s.action != SeatAction.requesting;
        return MtScreen(
          title: l10n.seatReqTitle,
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canPay ? cubit.request : null,
                  child: Text(
                    quote == null
                        ? l10n.seatSoon
                        : cap != null && cap.isFull
                        ? l10n.seatActFull
                        : l10n.seatReqPay(
                            MtFormat.money(context, quote.firstChargeCents),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.seatReqStripe,
                style: TextStyle(fontSize: MtFontSize.base, color: c.textDim),
              ),
            ],
          ),
          children: [
            MtPageTitle(l10n.seatReqHeading, subtitle: l10n.seatReqSub),
            for (final tier in ClaudeTier.values) ...[
              _TierTile(
                name: tier == ClaudeTier.premium
                    ? l10n.seatTierPremium
                    : l10n.seatTierStandard,
                description: tier == ClaudeTier.premium
                    ? l10n.seatTierPremiumDesc
                    : l10n.seatTierStandardDesc,
                priceCents: kTierMonthlyCents[tier],
                selected: s.selectedTier == tier,
                onTap: kTierMonthlyCents[tier] == null
                    ? null
                    : () => cubit.selectTier(tier),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            if (quote != null)
              MtPriceCard(
                heading: l10n.ladderPlan(tierName),
                rows: [
                  MtPriceRow(
                    label: l10n.ladderPublic,
                    value: MtFormat.moneyShort(context, quote.listCents),
                    struck: true,
                  ),
                  MtPriceRow(
                    label: l10n.ladderWith,
                    value: l10n.ladderDiscount(50),
                    accent: true,
                  ),
                ],
                highlightLabel: l10n.ladderToday,
                highlightValue: MtFormat.money(context, quote.firstChargeCents),
                highlightNote: l10n.ladderDays(
                  quote.daysToCharge,
                  MtFormat.date(context, quote.chargeDate),
                ),
                footerLabel: l10n.ladderThen(
                  MtFormat.dayMonth(context, quote.chargeDate),
                ),
                footerValue: MtFormat.money(context, quote.monthlyCents),
              ),
            if (cap != null) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.seatCapTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.seatCapLeft(cap.free, cap.total),
                      textAlign: TextAlign.end,
                      style: TextStyle(color: c.textDim),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: cap.total == 0 ? 0 : cap.free / cap.total,
                  minHeight: 8,
                  color: c.accent,
                  backgroundColor: c.line,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.seatInviteNote,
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
}

class _TierTile extends StatelessWidget {
  const _TierTile({
    required this.name,
    required this.description,
    required this.priceCents,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String description;
  final int? priceCents;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: context.mtShape.radiusLg,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(16),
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        fontWeight: FontWeight.w700,
                        color: onTap == null ? c.textDim : c.text,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: MtFontSize.base,
                        height: 1.35,
                        color: c.textDim,
                      ),
                    ),
                    if (priceCents == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.seatSoon.toUpperCase(),
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: c.textDim,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (priceCents != null) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MtFormat.moneyShort(context, priceCents!),
                      style: TextStyle(
                        fontSize: MtFontSize.md,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    Text(l10n.seatPerMonth, style: TextStyle(color: c.textDim)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
