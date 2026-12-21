import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// Tier choice card (`MtTierOption`): hexagon radio, name, price in mono
/// `accent`, three facts, optional "Más uso" flag and "Hoy pagas".
class MtTierOption extends StatelessWidget {
  const MtTierOption({
    required this.tier,
    required this.selected,
    required this.onTap,
    required this.offer,
    this.firstCharge,
    this.showToday = false,
    super.key,
  });

  final ClaudeTier tier;
  final bool selected;
  final VoidCallback? onTap;
  final ClaudeTierOffer? offer;
  final ClaudeFirstCharge? firstCharge;
  final bool showToday;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final premium = tier == ClaudeTier.premium;
    final price = offer?.priceCents;
    final available = offer?.available ?? false;
    final usage =
        offer?.usage?.replaceAll('.', ',') ?? (premium ? '6,25' : '1,25');
    final facts = <(String, bool)>[
      (l10n.clUsageSession(usage), false),
      (l10n.clCodeIncluded, false),
      if (premium && offer?.listPriceCents != null && price != null)
        (
          l10n.clListPrice(
            context.moneyShort(offer!.listPriceCents!),
            '${(100 - price * 100 / offer!.listPriceCents!).round()} %',
          ),
          false,
        )
      else if (!premium)
        (l10n.clDailyUse, false),
    ];
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      enabled: available,
      label: context.tierName(tier),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: available ? onTap : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(selected ? 15 : 16),
              decoration: BoxDecoration(
                color: c.inkRaised,
                borderRadius: context.mtShape.radiusLg,
                border: Border.all(
                  color: selected ? c.accent : c.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Radio(selected: selected),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.tierName(tier),
                          style: TextStyle(
                            fontSize: MtFontSize.md,
                            fontWeight: FontWeight.w700,
                            color: available ? c.text : c.textDim,
                          ),
                        ),
                      ),
                      if (!available)
                        Text(
                          l10n.clUnavailable,
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            color: c.textDim,
                          ),
                        )
                      else if (price != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              context.moneyShort(price),
                              style: mtMono(c.accent, MtFontSize.lg),
                            ),
                            Text(
                              l10n.clPerMonth,
                              style: TextStyle(
                                fontSize: MtFontSize.sm,
                                color: c.textDim,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (available) ...[
                    const SizedBox(height: 12),
                    for (final (f, _) in facts) _Fact(text: f),
                    if (showToday && firstCharge != null)
                      _Fact(
                        bold: true,
                        text: firstCharge!.freeStart
                            ? l10n.clFreeUntil(
                                context.dayMonth(
                                  firstCharge!.anchor.subtract(
                                    const Duration(days: 1),
                                  ),
                                ),
                              )
                            : l10n.clPayToday,
                        amount: firstCharge!.freeStart
                            ? null
                            : context.money(firstCharge!.amountCents),
                      ),
                  ],
                ],
              ),
            ),
            if (premium && available)
              Positioned(
                right: 16,
                top: -11,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: context.mtShape.radiusSm,
                  ),
                  child: Text(
                    l10n.clMoreUse,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      fontWeight: FontWeight.w700,
                      color: c.onAccent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return SizedBox(
      width: 24,
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: ShapeDecoration(
              shape: MtHexagon(
                side: BorderSide(
                  color: selected ? c.accent : c.stateOff,
                  width: 3,
                ),
              ),
            ),
          ),
          if (selected)
            Container(
              width: 12,
              height: 12,
              decoration: ShapeDecoration(
                shape: const MtHexagon(),
                color: c.accent,
              ),
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.text, this.amount, this.bold = false});
  final String text;
  final String? amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(left: 18, top: 2, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 8,
              height: 8,
              decoration: ShapeDecoration(
                shape: const MtHexagon(),
                color: c.accent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: text),
                  if (amount != null) ...[
                    const TextSpan(text: ' '),
                    TextSpan(
                      text: amount,
                      style: mtMono(c.text, MtFontSize.sm),
                    ),
                  ],
                ],
              ),
              style: TextStyle(
                fontSize: MtFontSize.sm,
                height: 1.45,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Price ladder rows (13 with hairlines); the [big] row is 16 / 700 with the
/// value 20 in `accent`.
class MtLadderRow extends StatelessWidget {
  const MtLadderRow({
    required this.label,
    required this.value,
    this.big = false,
    this.wordValue = false,
    this.last = false,
    super.key,
  });

  final String label;
  final String value;
  final bool big;

  /// The value is a word ("Cuando quieras"), never in mono.
  final bool wordValue;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: big ? MtFontSize.base : MtFontSize.sm,
                fontWeight: big ? FontWeight.w700 : FontWeight.w400,
                height: 1.45,
                color: big ? c.text : c.textDim,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: wordValue
                ? TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  )
                : mtMono(
                    big ? c.accent : c.text,
                    big ? MtFontSize.md : MtFontSize.sm,
                  ),
          ),
        ],
      ),
    );
  }
}
