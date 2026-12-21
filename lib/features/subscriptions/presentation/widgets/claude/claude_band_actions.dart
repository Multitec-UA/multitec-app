import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_surface.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_words.dart';

/// "Gestionar" (filled) and "Añadir cuenta" (outline) while there is room;
/// when there is none the button goes and one dim sentence says why.
class ClaudeBandActions extends StatelessWidget {
  const ClaudeBandActions({
    required this.claude,
    required this.nav,
    this.offline = false,
    super.key,
  });

  final ClaudeAccounts claude;
  final ClaudeNav nav;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final manage = MtBtn(
      label: l10n.clManage,
      onPressed: offline ? null : nav.manage,
      expand: true,
    );
    final canAdd =
        claude.canAdd && context.serverAllows(ServerFeature.seatRequest);
    if (canAdd) {
      final add = MtBtn(
        label: l10n.clAdd,
        icon: Icons.add,
        kind: MtBtnKind.outline,
        onPressed: offline ? null : nav.add,
        expand: true,
      );
      // Desktop: side by side at their own widths (DK1-7).
      if (context.isDesktop) {
        return Wrap(spacing: 8, runSpacing: 8, children: [manage, add]);
      }
      // Side by side only when "Añadir cuenta" fits on one line in half the
      // band; otherwise one under the other (R2-5).
      return LayoutBuilder(
        builder: (context, box) {
          final label = TextPainter(
            text: TextSpan(
              text: l10n.clAdd,
              style: const TextStyle(
                fontFamily: MtTypography.family,
                fontSize: MtFontSize.base,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          // Icon 18 + gap 8 + padding 2 x 20 + border 2 x 2.
          final needed = label.width + 18 + 8 + 40 + 4;
          label.dispose();
          if ((box.maxWidth - 8) / 2 >= needed) {
            return Row(
              children: [
                Expanded(child: manage),
                const SizedBox(width: 8),
                Expanded(child: add),
              ],
            );
          }
          return Column(children: [manage, const SizedBox(height: 8), add]);
        },
      );
    }
    final why = claudeAddBlockedNote(context, claude);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        manage,
        if (why != null) ...[const SizedBox(height: 12), ClaudeDimNote(why)],
      ],
    );
  }
}

/// Why "Añadir" is not offered, in one sentence; null when there is no need
/// to say anything.
String? claudeAddBlockedNote(BuildContext context, ClaudeAccounts c) {
  final l10n = context.l10n;
  switch (c.addBlocked) {
    case ClaudeAddBlocked.allWorkspacesTaken:
      final ending = c.cancelling.firstOrNull;
      if (ending?.accessUntil != null) {
        return l10n.clFullEndsNote(
          context.tierWord(ending!.tier),
          context.dayMonth(ending.accessUntil!),
        );
      }
      // One account per espacio is the rule, but a member can also be in an
      // espacio without a paid account (an invitation, the owner): then
      // "one in each" would be false.
      return c.count >= 2 ? l10n.clFullNote : l10n.clFullNoteMember;
    case ClaudeAddBlocked.programmeFull:
      return l10n.clProgrammeFullNote;
    case ClaudeAddBlocked.noWorkspace:
      // The reason and what to do, not the title again (R4-design 6).
      return l10n.clNoWorkspaceNote;
    case ClaudeAddBlocked.notMember:
      return l10n.clNotMemberNote;
    case ClaudeAddBlocked.unknown:
    case null:
      return null;
  }
}
