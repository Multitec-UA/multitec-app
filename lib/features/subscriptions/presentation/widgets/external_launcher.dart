import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a Stripe page in the browser; says so when it cannot.
Future<void> openExternal(BuildContext context, Uri url) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.commonOpenFailed;
  var ok = false;
  try {
    ok = await launchUrl(url, mode: LaunchMode.externalApplication);
  } on Object {
    ok = false;
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(message)));
}
