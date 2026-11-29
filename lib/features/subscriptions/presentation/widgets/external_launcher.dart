import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// How a link leaves the app: always to the phone's own apps, never an
/// in-app browser.
///
/// - Android and iOS: `externalApplication`, so the system picks the app that
///   owns the link (Gmail for `mailto:`, Discord for `discord.gg`, Maps,
///   Calendar, Drive, Chat, Telegram, WhatsApp...) and the browser otherwise.
/// - Web: an `https` link opens a new tab, which Android hands to the app
///   that owns it; `mailto:`, `tel:` and the like open in the same tab, so
///   the mail or phone app opens and no empty tab stays behind.
({LaunchMode mode, String? windowName}) externalLaunch(
  Uri url, {
  bool web = kIsWeb,
}) {
  final isWebLink = url.scheme == 'https' || url.scheme == 'http';
  return (
    mode: LaunchMode.externalApplication,
    windowName: web && !isWebLink ? '_top' : null,
  );
}

/// Opens [url] outside the app (see [externalLaunch]). False when nothing
/// could open it.
Future<bool> launchExternal(Uri url) async {
  final how = externalLaunch(url);
  try {
    return await launchUrl(
      url,
      mode: how.mode,
      webOnlyWindowName: how.windowName,
    );
  } on Object {
    return false;
  }
}

/// Opens a link outside the app; says so when it cannot.
Future<void> openExternal(BuildContext context, Uri url) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.commonOpenFailed;
  if (!await launchExternal(url)) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
