import 'package:flutter/material.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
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
