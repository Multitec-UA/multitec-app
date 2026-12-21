import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_surface.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_seat_rows.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_sell.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// The Claude band of Planes (`MtClaudeBand`): sells both tiers without an
/// account, lists every account with its own espacio and date otherwise.
class ClaudeBand extends StatelessWidget {
  const ClaudeBand({
    required this.claude,
    required this.nav,
    this.isMember = true,
    this.offline = false,
    this.failed = false,
    this.onRetry,
    super.key,
  });

  /// Null while loading or when it could not be read ([failed]).
  final ClaudeAccounts? claude;
  final ClaudeNav nav;
  final bool isMember;
  final bool offline;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = claude;
    return MtBandSurface(
      child: Builder(
        builder: (context) {
          if (c == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MtBandKicker(),
                MtBandTitle(failed ? l10n.errorCardTitle : l10n.clYourAccount),
                if (failed) ...[
                  const SizedBox(height: 4),
                  ClaudeDimNote(l10n.errorCardBody),
                  if (onRetry != null) ...[
                    const SizedBox(height: 12),
                    MtBtn(
                      label: l10n.retry,
                      onPressed: onRetry,
                      kind: MtBtnKind.line,
                      expand: true,
                    ),
                  ],
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: MtSkeleton(height: 64),
                  ),
              ],
            );
          }
          if (c.isEmpty) {
            return ClaudeSell(
              claude: c,
              nav: nav,
              isMember: isMember,
              offline: offline,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MtBandKicker(),
              MtBandTitle(
                c.count == 1 ? l10n.clYourAccount : l10n.clYourAccounts,
                count: c.count,
              ),
              const SizedBox(height: 12),
              for (final a in c.accounts) MtSeatRow(account: a),
              MtMonthTotal(
                cents: c.monthTotalCents,
                note: context.claudeNextLine(c),
              ),
              const SizedBox(height: 12),
              ClaudeBandActions(claude: c, nav: nav, offline: offline),
            ],
          );
        },
      ),
    );
  }
}
