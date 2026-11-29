import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

IconData linkIcon(QuickLink l) => switch (l.id) {
  // The board's links look the same here as in Servicios (R2-10).
  'cms' => Icons.edit,
  'claude-board' => Icons.table_chart,
  'discord' => Icons.groups_outlined,
  'telegram' => Icons.send_outlined,
  'whatsapp' => Icons.forum_outlined,
  'library' => Icons.menu_book_outlined,
  'mail' => Icons.mail_outline,
  'rooms' => Icons.meeting_room_outlined,
  'drive' => Icons.folder_open,
  'printer' => Icons.view_in_ar_outlined,
  'rockets' || 'devfest' || 'gamejam' => Icons.public,
  'infohub' => Icons.info_outline,
  _ => switch (l.category) {
    QuickLinkCategory.community => Icons.groups_outlined,
    QuickLinkCategory.learning => Icons.school_outlined,
    QuickLinkCategory.tools => Icons.build_outlined,
    QuickLinkCategory.events => Icons.event_outlined,
    QuickLinkCategory.board => Icons.article_outlined,
  },
};

/// The app's own name and line for a link Servicios also shows, so one link
/// never has two names; the server's texts for the rest.
(String, String?) linkTexts(BuildContext context, QuickLink l) {
  final l10n = context.l10n;
  return switch (l.id) {
    'cms' => (l10n.svCmsTitle, l10n.svCmsSub),
    'claude-board' => (l10n.svClaudeBoardTitle, l10n.svClaudeBoardSub),
    _ => (l.title, l.description),
  };
}

/// A directory row: icon, title, description, favourite star and the
/// "opens outside the app" mark.
class LinkTile extends StatelessWidget {
  const LinkTile({
    required this.link,
    required this.onOpen,
    this.onFavourite,
    super.key,
  });

  final QuickLink link;
  final VoidCallback onOpen;
  final VoidCallback? onFavourite;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final (title, subtitle) = linkTexts(context, link);
    return Row(
      children: [
        Expanded(
          child: MtActionTile(
            icon: linkIcon(link),
            title: title,
            subtitle: subtitle,
            external: true,
            trailing: onFavourite == null,
            onTap: onOpen,
          ),
        ),
        if (onFavourite != null)
          IconButton(
            tooltip: link.favourite
                ? context.l10n.linkUnfavourite
                : context.l10n.linkFavourite,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onFavourite,
            icon: Icon(
              link.favourite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: link.favourite ? c.accent : c.textDim,
            ),
          ),
      ],
    );
  }
}
