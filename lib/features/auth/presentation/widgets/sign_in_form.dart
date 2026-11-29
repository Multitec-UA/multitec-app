import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/dialogs/info_dialog.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';

/// One button, Google, and a help link: the app has no other way in.
class SignInForm extends StatelessWidget {
  const SignInForm({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<SignInCubit, bool>(
      (c) => c.state.status.isLoading,
    );
    final c = context.mtColors;
    final s = context.mtSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: s.tapLg,
          child: FilledButton.icon(
            key: const Key('sign-in-google'),
            onPressed: isLoading
                ? null
                : () => context.read<SignInCubit>().signInWithGoogle(),
            icon: isLoading
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.onAccent,
                    ),
                  )
                : const Icon(Icons.login, size: 20),
            label: Text(
              context.l10n.signInWithGoogle,
              style: const TextStyle(
                fontSize: MtFontSize.base,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(height: s.s2),
        TextButton(
          onPressed: isLoading
              ? null
              : () => showInfoDialog(
                  context: context,
                  content: context.l10n.signInHelpContent,
                  actionButtonText: context.l10n.understood,
                ),
          child: Text(context.l10n.needHelpQuestion),
        ),
      ],
    );
  }
}
