import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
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
