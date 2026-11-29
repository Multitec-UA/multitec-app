import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Logo, bell (with unread dot) and avatar, shared by the tabs. The avatar
/// is the Google photo or a silhouette (S-10); tapping it offers "Cambiar
/// foto". Long-press on it opens the hidden demo switch.
class ShellTopBar extends StatelessWidget {
  const ShellTopBar({
    required this.name,
    required this.unread,
    this.photoUrl,
    this.loading = false,
    this.onBell,
    this.onAvatar,
    this.onAvatarLongPress,
    super.key,
  });

  final String name;
  final String? photoUrl;
  final bool loading;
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
            MtAvatar(
              url: photoUrl,
              loading: loading,
              semanticLabel: l10n.avatarLabel(name),
              onTap: onAvatar,
              onLongPress: onAvatarLongPress,
            ),
          ],
        ),
      ),
    );
  }
}
