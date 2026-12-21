import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

/// A page only a visitor needs (join, application). A member who lands on
/// it from an old link or a typed address is sent to [onMember] instead of
/// being sold the fee they already pay (R2-11).
class VisitorsOnly extends StatefulWidget {
  const VisitorsOnly({
    required this.child,
    required this.onMember,
    this.keepWithApplication = false,
    super.key,
  });

  final Widget child;
  final VoidCallback onMember;

  /// The application page stays for a member who still has an application
  /// to read (just approved, for example).
  final bool keepWithApplication;

  @override
  State<VisitorsOnly> createState() => _VisitorsOnlyState();
}

class _VisitorsOnlyState extends State<VisitorsOnly> {
  bool _sent = false;

  bool _isMember(SubscriptionsState s) =>
      (s.profile?.role.isMember ?? false) &&
      !(widget.keepWithApplication && s.membership?.application != null);

  void _leave() {
    if (_sent) return;
    _sent = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMember();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubscriptionsCubit, SubscriptionsState>(
      listenWhen: (a, b) => _isMember(a) != _isMember(b),
      listener: (context, s) {
        if (_isMember(s)) _leave();
      },
      builder: (context, s) {
        if (!_isMember(s)) return widget.child;
        _leave();
        return const SizedBox.shrink();
      },
    );
  }
}
