import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';

/// The sections of Servicios (S-5). "Tus suscripciones" is always first and
/// "Junta" (board only) always last; the chips filter the three long ones.
enum ServiceGroup { multitec, google, community, board }

/// One service the app knows: its section, icon and whether it opens a
/// screen of the app. Names and descriptions are the app's own (ARB), so a
/// Spanish UI never shows an English text from the server; the server only
/// says which ids exist, their URLs and live status.
class ServiceSpec {
  const ServiceSpec(this.id, this.group, this.icon, {this.insideApp = false});

  final String id;
  final ServiceGroup group;
  final IconData icon;
  final bool insideApp;
}

const List<ServiceSpec> serviceCatalogue = [
  ServiceSpec(
    'minecraft',
    ServiceGroup.multitec,
    Icons.view_in_ar_outlined,
    insideApp: true,
  ),
  ServiceSpec('books', ServiceGroup.multitec, Icons.menu_book),
  ServiceSpec('info', ServiceGroup.multitec, Icons.description),
  ServiceSpec('portal', ServiceGroup.multitec, Icons.space_dashboard_outlined),
  ServiceSpec('mail', ServiceGroup.google, Icons.mail),
  ServiceSpec('calendar', ServiceGroup.google, Icons.calendar_month),
  ServiceSpec('drive', ServiceGroup.google, Icons.add_to_drive),
  ServiceSpec('chat', ServiceGroup.google, Icons.chat),
  ServiceSpec('directory', ServiceGroup.google, Icons.contact_page),
  ServiceSpec('discord', ServiceGroup.community, Icons.sports_esports),
  ServiceSpec('web', ServiceGroup.community, Icons.public),
  ServiceSpec('claude-board', ServiceGroup.board, Icons.table_chart),
  ServiceSpec('cms', ServiceGroup.board, Icons.edit),
];

/// The title, subtitle and whether the subtitle is live, of service [id].
(String, String?, bool) serviceTexts(
  BuildContext context,
  AppLocalizations l10n,
  ServicesState s,
  String id,
) {
  final mc = s.minecraft;
  final books = s.highlights?.libraryBooks ?? 0;
  final discord = s.highlights?.discordOnline ?? 0;
  return switch (id) {
    'minecraft' => (
      'Minecraft',
      mc == null
          ? l10n.svMinecraftSub
          : mc.online
          ? l10n.svMinecraftOnline('${mc.playersOnline}')
          : l10n.svMinecraftOffline,
      mc != null,
    ),
    'books' => (
      l10n.svLibraryTitle,
      books > 0
          ? l10n.svBooksCount(
              MtFormatNumbers.grouped(Localizations.localeOf(context), books),
            )
          : l10n.svBooksSub,
      false,
    ),
    'info' => (l10n.svInfoTitle, l10n.svInfoSub, false),
    'portal' => (l10n.svPortalTitle, l10n.svPortalSub, false),
    'mail' => (l10n.svMailTitle, l10n.svMailSub, false),
    'calendar' => (l10n.svCalendarTitle, l10n.svCalendarSub, false),
    'drive' => (l10n.svDriveTitle, l10n.svDriveSub, false),
    'chat' => (l10n.svChatTitle, l10n.svChatSub, false),
    'directory' => (l10n.svDirectoryTitle, l10n.svDirectorySub, false),
    // A live count only above zero (D1 finding 19).
    'discord' => (
      'Discord',
      discord > 0 ? l10n.svDiscordOnline('$discord') : l10n.svDiscordSub,
      discord > 0,
    ),
    'web' => ('multitecua.com', l10n.svWebSub, false),
    'claude-board' => (l10n.svClaudeBoardTitle, l10n.svClaudeBoardSub, false),
    'cms' => (l10n.svCmsTitle, l10n.svCmsSub, false),
    _ => (id, null, false),
  };
}

/// "1.329" in Spanish, "1,329" in English.
abstract final class MtFormatNumbers {
  static String grouped(Locale locale, int n) {
    final sep = locale.languageCode == 'es' ? '.' : ',';
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(sep);
      b.write(s[i]);
    }
    return b.toString();
  }
}
