import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

typedef SubscriptionsChildren =
    List<Widget> Function(BuildContext context, SubscriptionsState state);
typedef SubscriptionsBottom =
    Widget? Function(BuildContext context, SubscriptionsState state);

/// Detail screen fed by [SubscriptionsCubit]: skeleton on first load, a human
/// error with "Reintentar" when nothing loaded, an offline banner over old data
/// and "Actualizado hace N min" at the end.
class SubscriptionsScaffold extends StatefulWidget {
  const SubscriptionsScaffold({
    required this.title,
    required this.children,
    this.bottom,
    this.showUpdated = true,
    this.clock = DateTime.now,
    super.key,
  });

  final String title;
  final SubscriptionsChildren children;
  final SubscriptionsBottom? bottom;

  /// "Actualizado hace N min" only where the screen reads the feed.
  final bool showUpdated;
  final Clock clock;

  @override
  State<SubscriptionsScaffold> createState() => _SubscriptionsScaffoldState();
}

class _SubscriptionsScaffoldState extends State<SubscriptionsScaffold> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SubscriptionsCubit>();
    return BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final now = widget.clock();
        late final List<Widget> kids;
        if (state.isLoading || (!state.isReady && !state.isError)) {
          kids = const [SubscriptionsSkeleton()];
        } else if (state.isError) {
          kids = [
            const SizedBox(height: 48),
            MtEmptyState(
              title: l10n.errorCardTitle,
              body: l10n.errorCardBody,
              icon: Icons.cloud_off_rounded,
              actionLabel: l10n.retry,
              onAction: cubit.load,
            ),
          ];
        } else {
          kids = [
            if (state.isStale) ...[
              MtOfflineBanner(
                age: state.lastUpdated == null
                    ? null
                    : now.difference(state.lastUpdated!),
                onRetry: cubit.load,
              ),
              const SizedBox(height: 12),
            ],
            ...widget.children(context, state),
            if (widget.showUpdated)
              UpdatedAt(lastUpdated: state.lastUpdated, now: now),
          ];
        }
        return MtScreen(
          title: widget.title,
          onRefresh: cubit.refresh,
          bottom: state.isReady ? widget.bottom?.call(context, state) : null,
          children: kids,
        );
      },
    );
  }
}

/// Two grey cards while the first load runs.
class SubscriptionsSkeleton extends StatelessWidget {
  const SubscriptionsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 2; i++) ...[
          const MtSkeleton(height: 180, radius: 14),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
