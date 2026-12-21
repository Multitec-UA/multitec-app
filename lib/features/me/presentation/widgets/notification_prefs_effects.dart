import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_state.dart';

/// Tells the member when a notification switch could not be saved.
class NotificationPrefsEffects extends StatelessWidget {
  const NotificationPrefsEffects({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationPrefsCubit, NotificationPrefsState>(
      listenWhen: (a, b) => a.saveFailure == null && b.saveFailure != null,
      listener: (context, _) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.yoNotifySaveFailed))),
      child: child,
    );
  }
}
