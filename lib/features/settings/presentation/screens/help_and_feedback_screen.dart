import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/appbar/mt_appbar.dart';
import 'package:multitec_app/core/ui/components/lists/mt_list_tile.dart';
import 'package:multitec_app/core/ui/design/foundations/spacings.dart';
import 'package:multitec_app/core/ui/design/theme/app_colors_extension.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Bug reports and ideas go to the association's board, not to one person.
const feedbackEmail = 'direccion@multitecua.com';

/// The `mailto:` link that opens the feedback mail with its template.
Uri feedbackMailUri({required String subject, required String body}) =>
    Uri.parse(
      'mailto:$feedbackEmail'
      '?subject=${Uri.encodeComponent(subject)}'
      '&body=${Uri.encodeComponent(body)}',
    );

class HelpAndFeedbackScreen extends StatelessWidget {
  const HelpAndFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: MultitecAppBar(
        showTitleLogo: false,
        title: context.l10n.helpAndFeedbackTitle,
      ),
      body: Padding(
        padding: paddings.all.s16,
        child: Column(
          children: [
            spacings.y.s16,
            MTSettingsTile(
              title: context.l10n.reportBugTitle,
              subtitle: context.l10n.reportBugSubtitle,
              leading: Icon(
                Icons.bug_report_rounded,
                color: context.colors.primaryBase,
              ),
              onTap: () => openExternal(
                context,
                feedbackMailUri(
                  subject: context.l10n.reportBugEmailSubject,
                  body: context.l10n.reportBugEmailBody,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
