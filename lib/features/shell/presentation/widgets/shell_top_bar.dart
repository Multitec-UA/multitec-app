import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Logo, bell (with unread dot) and avatar, shared by the tabs. Long-press on
/// the avatar opens the hidden demo switch.
class ShellTopBar extends StatelessWidget {
  const ShellTopBar({
    required this.initial,
    required this.unread,
    this.onBell,
    this.onAvatar,
    this.onAvatarLongPress,
    super.key,
  });

  final String initial;
  final int unread;
  final VoidCallback? onBell;
  final VoidCallback? onAvatar;
  final VoidCallback? onAvatarLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Container(
              width: 24,
              height: 22,
              decoration: ShapeDecoration(
                shape: const MtHexagon(),
                color: c.accent,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'MULTITEC',
              style: TextStyle(
                fontSize: MtFontSize.base,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
                color: c.text,
              ),
            ),
            const Spacer(),
            Semantics(
              button: true,
              label: l10n.homeNotifications,
              child: InkWell(
                onTap: onBell,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.notifications, size: 26, color: c.text),
                      if (unread > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: ShapeDecoration(
                              shape: const MtHexagon(),
                              color: c.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: l10n.homeAccount,
              child: GestureDetector(
                onTap: onAvatar,
                onLongPress: onAvatarLongPress,
                child: Container(
                  width: 48,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    shape: const MtHexagon(),
                    color: c.accent,
                  ),
                  child: Text(
                    initial.toUpperCase(),
                    style: TextStyle(
                      fontSize: MtFontSize.base,
                      fontWeight: FontWeight.w700,
                      color: c.onAccent,
                    ),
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
