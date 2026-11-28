import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// A notice from the board: title, date, summary and the link when there is
/// one.
class AnnouncementDetailScreen extends StatelessWidget {
  const AnnouncementDetailScreen({required this.announcement, super.key});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final url = announcement.url;
    return MtScreen(
      title: l10n.noticeTitle,
      bottom: url == null
          ? null
          : SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => openExternal(context, url),
                icon: const Icon(Icons.open_in_new_rounded, size: 20),
                label: Text(l10n.noticeOpen),
              ),
            ),
      children: [
        MtPageTitle(
          announcement.title,
          kicker: MtFormat.date(context, announcement.publishedAt),
        ),
        Text(
          announcement.summary,
          style: TextStyle(
            fontSize: MtFontSize.md,
            height: 1.45,
            color: c.text,
          ),
        ),
      ],
    );
  }
}
