import 'package:flutter/material.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/dialogs/confirmation_dialog.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';

/// Asks first, then signs out; the router sends the member to the sign-in
/// screen when the session ends.
Future<void> confirmSignOut(BuildContext context) => showConfirmationDialog(
  context: context,
  title: context.l10n.signOutDialogTitle,
  content: context.l10n.signOutDialogContent,
  confirmText: context.l10n.signOutConfirm,
  onConfirm: () => locator<SignOutUseCase>()(),
);
