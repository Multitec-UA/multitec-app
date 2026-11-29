import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Google's page where the member changes the photo (S-10).
final Uri googlePhotoPage = Uri.parse(
  'https://myaccount.google.com/personal-info',
);

/// "Cambiar foto" (`MtPhotoSheet`, mockup 11b): the photo lives in Google,
/// the app only links there. Opens outside the app (S-9).
Future<void> showPhotoSheet(BuildContext context, MemberProfile? profile) {
  final l10n = context.l10n;
  final url = Uri.tryParse(profile?.changePhotoUrl ?? '') ?? googlePhotoPage;
  final hasPhoto = profile?.photoUrl != null;
  // Desktop: a centred dialog (DESKTOP.md §8, mockup 08; DK1-11).
  if (context.isDesktop) {
    return showMtSheet<void>(
      context,
      // 560: both actions on one line at their own widths.
      width: 560,
      builder: (ctx) => MtDialogBody(
        title: hasPhoto ? l10n.phPhotoTitle : l10n.phNoPhotoTitle,
        leading: MtAvatar(
          url: profile?.photoUrl,
          size: MtAvatarSize.large,
          semanticLabel: l10n.avatarLabel(profile?.displayName ?? ''),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.phBody),
            const SizedBox(height: 8),
            Text(l10n.phNote, style: const TextStyle(fontSize: MtFontSize.sm)),
          ],
        ),
        actions: [
          MtBtn(
            label: l10n.phButton,
            icon: Icons.photo_camera,
            trailingIcon: Icons.open_in_new,
            autofocus: true,
            onPressed: () {
              Navigator.of(ctx).pop();
              openExternal(context, url);
            },
          ),
          MtBtn(
            label: l10n.phClose,
            kind: MtBtnKind.line,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    barrierColor: MtPalette.gris5.withValues(alpha: 0.62),
    backgroundColor: context.mtColors.inkRaised,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.mtShape.rXl),
      ),
    ),
    builder: (ctx) {
      final c = ctx.mtColors;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MtAvatar(
                    url: profile?.photoUrl,
                    size: MtAvatarSize.large,
                    semanticLabel: l10n.avatarLabel(profile?.displayName ?? ''),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasPhoto ? l10n.phPhotoTitle : l10n.phNoPhotoTitle,
                          style: TextStyle(
                            fontSize: MtFontSize.base,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        Text(
                          l10n.phBody,
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            height: 1.45,
                            color: c.textDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              MtBtn(
                label: l10n.phButton,
                icon: Icons.photo_camera,
                trailingIcon: Icons.open_in_new,
                large: true,
                expand: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  openExternal(context, url);
                },
              ),
              const SizedBox(height: 8),
              Text(
                l10n.phNote,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
              ),
              const SizedBox(height: 12),
              MtBtn(
                label: l10n.phClose,
                kind: MtBtnKind.line,
                expand: true,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
