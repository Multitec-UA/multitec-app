import 'package:flutter/material.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Opens the Stripe billing portal (card and invoices live there).
Future<void> openBillingPortal(BuildContext context) async {
  final result = await locator<OpenBillingPortalUseCase>()();
  if (!context.mounted) return;
  await result.when(
    (url) => openExternal(context, url),
    (_) async => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.commonOpenFailed))),
  );
}

/// Opens the Stripe billing portal of the Claude seat (its card and its
/// monthly receipts).
Future<void> openSeatPortal(BuildContext context) async {
  final result = await locator<OpenBillingPortalUseCase>()(seat: true);
  if (!context.mounted) return;
  await result.when(
    (url) => openExternal(context, url),
    (_) async => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.commonOpenFailed))),
  );
}

/// Asks for the checkout page of a visitor and opens it.
Future<void> startJoin(BuildContext context) async {
  final result = await locator<GetJoinUrlUseCase>()();
  if (!context.mounted) return;
  await result.when(
    (url) => openExternal(context, url),
    (_) async => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.commonOpenFailed))),
  );
}

/// "Avisarme cuando haya plaza": joins the waitlist of the full programme.
Future<void> joinWaitlist(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = context.l10n.seatWaitlistDone;
  final failed = context.l10n.commonOpenFailed;
  final result = await locator<JoinClaudeWaitlistUseCase>()();
  result.when(
    (_) => messenger.showSnackBar(SnackBar(content: Text(done))),
    (_) => messenger.showSnackBar(SnackBar(content: Text(failed))),
  );
}
