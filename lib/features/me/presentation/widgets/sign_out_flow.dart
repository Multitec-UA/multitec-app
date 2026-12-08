import 'package:flutter/material.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt_dialog.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';

/// Asks first, then signs out; the router sends the member to the sign-in
/// screen when the session ends.
Future<void> confirmSignOut(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showMtConfirmDialog(
    context: context,
    title: l10n.signOutDialogTitle,
    content: l10n.signOutDialogContent,
    confirmText: l10n.signOutConfirm,
  );
  if (confirmed) await locator<SignOutUseCase>()();
}
