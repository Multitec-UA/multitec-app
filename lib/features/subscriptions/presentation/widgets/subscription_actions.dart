import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// True once an action finished: each result is one effect.
bool _finished(RequestStatus a, RequestStatus b) =>
    a != b && (b.isSuccess || b.isFailure);

/// What a finished [MembershipActionsCubit] action does on screen: the
/// Stripe page opens, or a snackbar says it could not.
class MembershipActionsEffects extends StatelessWidget {
  const MembershipActionsEffects({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MembershipActionsCubit, MembershipActionsState>(
      listenWhen: (a, b) => _finished(a.status, b.status),
      listener: (context, s) async {
        final url = s.redirect;
        if (s.status.isSuccess && url != null) {
          await openExternal(context, url);
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.commonOpenFailed)));
      },
      child: child,
    );
  }
}

/// What a finished [ClaudeAccountsCubit] action does on screen: the page
/// to open, the snackbar, and a fresh Claude band after cancel or resume.
class ClaudeAccountsEffects extends StatelessWidget {
  const ClaudeAccountsEffects({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClaudeAccountsCubit, ClaudeAccountsState>(
      listenWhen: (a, b) => _finished(a.status, b.status),
      listener: _onFinished,
      child: child,
    );
  }

  Future<void> _onFinished(BuildContext context, ClaudeAccountsState s) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    void say(String m) => messenger.showSnackBar(SnackBar(content: Text(m)));
    final action = s.action;
    if (action == null) return;
    if (s.status.isFailure) {
      say(
        action == ClaudeAccountAction.waitlist
            ? l10n.commonOpenFailed
            : s.failure.toLocalizedMessage(context),
      );
      return;
    }
    final redirect = s.redirect;
    switch (action) {
      case ClaudeAccountAction.portal:
        if (redirect != null) await openExternal(context, redirect);
      case ClaudeAccountAction.waitlist:
        say(l10n.seatWaitlistDone);
      case ClaudeAccountAction.add:
        if (redirect != null) await openExternal(context, redirect);
        say(l10n.clCheckoutOpened);
      case ClaudeAccountAction.cancel:
      case ClaudeAccountAction.resume:
        final subscriptions = context.read<SubscriptionsCubit>();
        if (redirect != null) {
          await openExternal(context, redirect);
        } else if (action == ClaudeAccountAction.resume) {
          say(l10n.clResumedSnack);
        } else {
          final id = s.accountId;
          final account = id == null
              ? null
              : subscriptions.state.claude?.byId(id);
          final until = account?.nextChargeDate?.subtract(
            const Duration(days: 1),
          );
          say(
            until == null
                ? l10n.clCancelledSnackNoDate
                : l10n.clCancelledSnack(MtFormat.date(context, until)),
          );
        }
        if (context.mounted) await subscriptions.load();
    }
  }
}
