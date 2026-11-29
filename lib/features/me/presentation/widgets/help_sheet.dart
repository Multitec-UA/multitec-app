import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/settings/presentation/screens/help_and_feedback_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Members' guides, the second choice of "Ayuda y sugerencias".
final Uri helpGuidesUrl = Uri.parse('https://info.multitecua.com/');

/// "Ayuda y sugerencias" in Yo (R3-functional 5): the row promises a way to
/// report a fault or propose an idea, so the first choice is the prepared mail
/// to the board; the members' guides come second. Both open outside the app.
Future<void> showHelpSheet(BuildContext context) {
  final l10n = context.l10n;
  final mail = feedbackMailUri(
    subject: l10n.reportBugEmailSubject,
    body: l10n.reportBugEmailBody,
  );
  // Desktop: a centred dialog, actions right-aligned (DK1-11).
  if (context.isDesktop) {
    return showMtSheet<void>(
      context,
      // 560: both actions on one line, as in the photo dialog (R4-desktop 12).
      width: 560,
      builder: (ctx) => MtDialogBody(
        title: l10n.yoHelpTitle,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.hlBody),
            const SizedBox(height: 8),
            const Text(
              feedbackEmail,
              style: TextStyle(fontSize: MtFontSize.sm),
            ),
          ],
        ),
        actions: [
          // No leading icons here: with them the two buttons need 533 px
          // and wrapped even at 560 (R4-desktop 12). The open-in-new mark
          // still says each one leaves the app.
          MtBtn(
            label: l10n.hlMail,
            trailingIcon: Icons.open_in_new,
            autofocus: true,
            onPressed: () {
              Navigator.of(ctx).pop();
              openExternal(context, mail);
            },
          ),
          MtBtn(
            label: l10n.hlGuides,
            trailingIcon: Icons.open_in_new,
            kind: MtBtnKind.line,
            onPressed: () {
              Navigator.of(ctx).pop();
              openExternal(context, helpGuidesUrl);
            },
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
              Text(
                l10n.yoHelpTitle,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.hlBody,
                style: TextStyle(
                  fontSize: MtFontSize.sm,
                  height: 1.45,
                  color: c.textDim,
                ),
              ),
              const SizedBox(height: 16),
              MtBtn(
                label: l10n.hlMail,
                icon: Icons.mail,
                trailingIcon: Icons.open_in_new,
                large: true,
                expand: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  openExternal(context, mail);
                },
              ),
              const SizedBox(height: 8),
              Text(
                feedbackEmail,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
              ),
              const SizedBox(height: 12),
              MtBtn(
                label: l10n.hlGuides,
                icon: Icons.menu_book,
                trailingIcon: Icons.open_in_new,
                kind: MtBtnKind.line,
                expand: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  openExternal(context, helpGuidesUrl);
                },
              ),
              const SizedBox(height: 8),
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
