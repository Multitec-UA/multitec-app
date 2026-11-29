import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// Words and numbers of the Claude screens, in one place so every screen
/// says the same thing (DESIGN-V2 glossary: "cuenta de Claude", Premium,
/// Estándar, espacio).
extension ClaudeWords on BuildContext {
  String tierName(ClaudeTier t) => switch (t) {
    ClaudeTier.premium => l10n.clTierPremium,
    ClaudeTier.standard => l10n.clTierStandard,
  };

  String tierWord(ClaudeTier t) => switch (t) {
    ClaudeTier.premium => l10n.clTierWordPremium,
    ClaudeTier.standard => l10n.clTierWordStandard,
  };

  String money(int cents, [String currency = 'EUR']) =>
      MtFormat.money(this, cents, currency);

  String moneyShort(int cents, [String currency = 'EUR']) =>
      MtFormat.moneyShort(this, cents, currency);

  /// "26 dic" with a non-breaking space.
  String dayMonth(DateTime d) => MtFormat.dayMonth(this, d);

  /// "Próximo cobro: 26 dic, 10,00 €." or the list of several dates, plus
  /// "La Estándar no se cobra más." for a cancelling account.
  String claudeNextLine(ClaudeAccounts c) {
    final l10n = this.l10n;
    final regular = c.upcoming.where((u) => !u.due).toList();
    final parts = regular
        .map((u) => l10n.clDateAmount(dayMonth(u.date), money(u.amountCents)))
        .toList();
    var text = '';
    if (parts.length == 1) {
      text = l10n.clNextOne(
        dayMonth(regular.first.date),
        money(regular.first.amountCents),
      );
    } else if (parts.length > 1) {
      final list = parts.length == 2
          ? '${parts[0]} ${l10n.clAnd} ${parts[1]}'
          : '${parts.sublist(0, parts.length - 1).join(', ')} '
                '${l10n.clAnd} ${parts.last}';
      text = l10n.clNextMany(list);
    }
    for (final a in c.cancelling) {
      text = '$text ${l10n.clNoMore(tierWord(a.tier))}'.trim();
    }
    return text;
  }
}

/// The Claude band's own colours (DESIGN-V2 `MtClaudeBand`): Gris 5 in light,
/// Rojo 5 with a Rojo 1 edge in dark; inside it text Gris 1, dim Gris, accent
/// Rojo 1, hairlines Gris 4 (dark: Rojo 4). Every component inside picks
/// them up through the theme, so a seat row looks right on the band.
class MtBandTheme extends StatelessWidget {
  const MtBandTheme({required this.child, super.key});

  final Widget child;

  static MtColors colors(Brightness b) {
    final dark = b == Brightness.dark;
    return MtColors.of(b).copyWith(
      ink: dark ? MtPalette.rojo5 : MtPalette.gris5,
      inkRaised: dark ? MtPalette.rojo5 : MtPalette.gris5,
      inkSunken: MtPalette.gris4,
      line: dark ? MtPalette.rojo4 : MtPalette.gris4,
      text: MtPalette.gris1,
      textDim: MtPalette.gris,
      accent: MtPalette.rojo1,
      onAccent: MtPalette.rojo5,
      // The page's hover red would sit under the dark label (R4-desktop 1).
      accentHover: MtPalette.rojo1Tint,
      warnText: MtPalette.rojo1,
      stateOff: MtPalette.gris3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! MtColors),
          colors(theme.brightness),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: MtPalette.gris1),
        child: child,
      ),
    );
  }
}

/// The band surface: radius 14, padding 16, three flat hexagons top right
/// (decorative, behind the content).
class MtBandSurface extends StatelessWidget {
  const MtBandSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return MtBandTheme(
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: dark ? MtPalette.rojo5 : MtPalette.gris5,
          borderRadius: context.mtShape.radiusXl,
          border: Border.all(color: dark ? MtPalette.rojo1 : MtPalette.gris4),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -38,
              width: 150,
              height: 130,
              child: ExcludeSemantics(
                child: Stack(
                  children: [
                    Positioned(
                      right: 22,
                      top: 12,
                      width: 96,
                      height: 84,
                      child: _Hex(dark ? MtPalette.rojo4 : MtPalette.rojo),
                    ),
                    const Positioned(
                      right: 6,
                      top: 92,
                      width: 44,
                      height: 38,
                      child: _Hex(MtPalette.gris4),
                    ),
                    Positioned(
                      right: 118,
                      top: 40,
                      width: 28,
                      height: 24,
                      child: _Hex(MtPalette.rojo1.withValues(alpha: 0.55)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}

class _Hex extends StatelessWidget {
  const _Hex(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(shape: const MtHexagon(), color: color),
  );
}

/// Kicker "CLAUDE PARA SOCIOS" in Rojo 1.
class MtBandKicker extends StatelessWidget {
  const MtBandKicker({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.clKicker.toUpperCase(),
    style: TextStyle(
      fontSize: MtFontSize.sm,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8,
      color: context.mtColors.accent,
    ),
  );
}

/// Band title 20 / 700, max width 250, with the count hexagon from 2.
class MtBandTitle extends StatelessWidget {
  const MtBandTitle(this.text, {this.count = 0, super.key});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 290),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: text),
              if (count >= 2)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: MtSeatCountBadge(count: count),
                  ),
                ),
            ],
          ),
          style: TextStyle(
            fontSize: MtFontSize.md,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: context.mtColors.text,
          ),
        ),
      ),
    );
  }
}

/// Hexagon 30x26 in Rojo 1 with the count in Rojo 5; only from 2 accounts.
class MtSeatCountBadge extends StatelessWidget {
  const MtSeatCountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 26,
    alignment: Alignment.center,
    decoration: const ShapeDecoration(
      shape: MtHexagon(),
      color: MtPalette.rojo1,
    ),
    child: Text(
      '$count',
      style: const TextStyle(
        fontSize: MtFontSize.sm,
        fontWeight: FontWeight.w700,
        color: MtPalette.rojo5,
      ),
    ),
  );
}

/// Tier badge, hexagon 40x44: Premium filled `accent` with "P"; Estándar a
/// 3 px `accent` outline with "E".
class MtTierBadge extends StatelessWidget {
  const MtTierBadge(this.tier, {super.key});

  final ClaudeTier tier;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final premium = tier == ClaudeTier.premium;
    return Container(
      width: 40,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: MtHexagon(
          side: premium
              ? BorderSide.none
              : BorderSide(color: c.accent, width: 3),
        ),
        color: premium ? c.accent : null,
      ),
      child: Text(
        premium ? 'P' : 'E',
        style: TextStyle(
          fontSize: MtFontSize.base,
          fontWeight: FontWeight.w700,
          color: premium ? c.onAccent : c.accent,
        ),
      ),
    );
  }
}

/// One Claude account in a list (`MtSeatRow`): badge, full name, "espacio ·
/// its own date", status word and amount on the right. Hairline on top.
class MtSeatRow extends StatelessWidget {
  const MtSeatRow({required this.account, this.first = false, super.key});

  final ClaudeAccount account;

  /// No hairline above the first row of a card.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final a = account;
    final ws = a.workspace.name;
    final sub = switch (a.state) {
      ClaudeAccountState.requested => l10n.clRowSubRequested(ws),
      ClaudeAccountState.cancelling when a.accessUntil != null =>
        l10n.clRowSubEnds(ws, context.dayMonth(a.accessUntil!)),
      ClaudeAccountState.pastDue when a.paymentFailedAt != null =>
        l10n.clRowSubFailed(ws, context.dayMonth(a.paymentFailedAt!)),
      _ when a.nextChargeDate != null => l10n.clRowSub(
        ws,
        context.dayMonth(a.nextChargeDate!),
      ),
      _ => ws,
    };
    final status = switch (a.state) {
      ClaudeAccountState.requested => MtStatusWord(l10n.clStateRequested),
      ClaudeAccountState.active => MtStatusWord(l10n.clStateActive),
      ClaudeAccountState.pastDue => MtStatusWord(
        l10n.clStateFailed,
        kind: MtStatusKind.warn,
      ),
      ClaudeAccountState.cancelling => MtStatusWord(
        a.accessUntil == null
            ? l10n.clNoCharges
            : l10n.clStateEnds(context.dayMonth(a.accessUntil!)),
        kind: MtStatusKind.off,
      ),
    };
    final amount = a.isCancelling || a.priceCents == null
        ? Text(
            l10n.clNoCharges,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          )
        : Text(
            l10n.clPerMonthShort(context.moneyShort(a.priceCents!, a.currency)),
            style: mtMono(
              c.text,
              MtFontSize.sm,
              w: FontWeight.w500,
            ).copyWith(fontWeight: FontWeight.w700),
          );
    return Semantics(
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: first ? null : Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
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
                      height: 1.25,
                      color: a.isCancelling ? c.textDim : c.text,
                    ),
                  ),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      height: 1.35,
                      color: c.textDim,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [status, const SizedBox(height: 2), amount],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Total al mes": top border 2 `line`, label 13 / 700 uppercase, value in
/// Martian Mono 20 / 700, then a note.
class MtMonthTotal extends StatelessWidget {
  const MtMonthTotal({required this.cents, this.note, super.key});

  final int cents;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  context.l10n.clMonthTotal.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: c.text,
                  ),
                ),
              ),
              Text(context.money(cents), style: mtMono(c.text, MtFontSize.md)),
            ],
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note!,
              style: TextStyle(
                fontSize: MtFontSize.sm,
                height: 1.45,
                color: c.textDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One row of "Próximos cobros": date box, what, amount.
class MtChargeRow extends StatelessWidget {
  const MtChargeRow({
    required this.date,
    required this.title,
    required this.amountCents,
    this.subtitle,
    this.due = false,
    this.last = false,
    super.key,
  });

  final DateTime date;
  final String title;
  final String? subtitle;
  final int amountCents;
  final bool due;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final warn = due ? c.warnText : null;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: MtFontSize.md,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                    color: warn ?? c.text,
                  ),
                ),
                Text(
                  MtFormat.monthShort(context, date).toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    height: 1.05,
                    color: warn ?? c.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: warn ?? c.text,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: MtFontSize.sm,
                      height: 1.35,
                      color: warn ?? c.textDim,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            context.money(amountCents),
            style: mtMono(warn ?? c.text, MtFontSize.base),
          ),
        ],
      ),
    );
  }
}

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

/// Text helpers that need the generated localizations type.
String claudeSummary(BuildContext context, ClaudeAccounts c) {
  final l10n = AppLocalizations.of(context);
  final parts = <String>[];
  final active = c.accounts
      .where((a) => a.state == ClaudeAccountState.active)
      .length;
  final requested = c.accounts
      .where((a) => a.state == ClaudeAccountState.requested)
      .length;
  final failed = c.accounts.where((a) => a.isPastDue).length;
  final ending = c.cancelling;
  if (active > 0) parts.add(l10n.clSumActive(active));
  if (requested > 0) parts.add(l10n.clSumRequested(requested));
  if (failed > 0) parts.add(l10n.clSumFailed(failed));
  if (ending.length == 1 && ending.first.accessUntil != null) {
    parts.add(l10n.clSumEnds(context.dayMonth(ending.first.accessUntil!)));
  } else if (ending.length > 1) {
    parts.add(l10n.clSumEndsMany('${ending.length}'));
  }
  return parts.isEmpty ? '' : '${parts.join(', ')}.';
}
