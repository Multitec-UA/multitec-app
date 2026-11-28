import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/demo_scenario_sheet.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// First tab: how are my two subscriptions (mockup 01A).
class PlanesScreen extends StatefulWidget {
  const PlanesScreen({
    required this.nav,
    this.clock = DateTime.now,
    this.showNextUp = true,
    this.onBell,
    this.onAvatar,
    super.key,
  });

  final PlanesNavigation nav;
  final Clock clock;
  final bool showNextUp;
  final VoidCallback? onBell;
  final VoidCallback? onAvatar;

  @override
  State<PlanesScreen> createState() => _PlanesScreenState();
}

class _PlanesScreenState extends State<PlanesScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SubscriptionsCubit>();
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
          builder: (context, state) {
            final now = widget.clock();
            final name = state.profile?.firstName ?? '';
            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _TopBar(
                    initial: name.isEmpty ? '' : name.characters.first,
                    onBell: widget.onBell,
                    onAvatar: widget.onAvatar,
                  ),
                  MtPageTitle(
                    l10n.homeTitle,
                    kicker: name.isEmpty ? null : l10n.homeGreeting(name),
                  ),
                  if (state.isStale) ...[
                    MtOfflineBanner(
                      age: state.lastUpdated == null
                          ? null
                          : now.difference(state.lastUpdated!),
                      onRetry: cubit.load,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (state.isReady)
                    SubscriptionsOverview(
                      membership: state.membership!,
                      seat: state.seat!,
                      now: now,
                      nav: widget.nav,
                    )
                  else if (state.isError)
                    MtEmptyState(
                      title: l10n.errorCardTitle,
                      body: l10n.errorCardBody,
                      icon: Icons.cloud_off_rounded,
                      actionLabel: l10n.retry,
                      onAction: cubit.load,
                    )
                  else
                    const SubscriptionsSkeleton(),
                  if (widget.showNextUp && state.isReady) ...[
                    const SizedBox(height: 24),
                    MtSectionHeader(l10n.homeNextTitle),
                    const _NextUp(),
                  ],
                  UpdatedAt(lastUpdated: state.lastUpdated, now: now),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.initial, this.onBell, this.onAvatar});

  final String initial;
  final VoidCallback? onBell;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Container(
            width: 24,
            height: 22,
            decoration: ShapeDecoration(
              shape: const MtHexagon(),
              color: c.accent,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'MULTITEC',
            style: TextStyle(
              fontSize: MtFontSize.base,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: c.text,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: l10n.homeNotifications,
            onPressed: onBell,
            icon: const Icon(Icons.notifications, size: 26),
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          ),
          const SizedBox(width: 4),
          Semantics(
            button: true,
            label: l10n.homeAccount,
            child: GestureDetector(
              onTap: onAvatar,
              onLongPress: () => showDemoScenarioSheet(context),
              child: Container(
                width: 48,
                height: 44,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  shape: const MtHexagon(),
                  color: c.accent,
                ),
                child: Text(
                  initial.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Next event and latest notice, from the demo repositories when registered.
class _NextUp extends StatefulWidget {
  const _NextUp();

  @override
  State<_NextUp> createState() => _NextUpState();
}

class _NextUpState extends State<_NextUp> {
  Future<List<Widget>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load(context);
  }

  @override
  Widget build(BuildContext context) {
    if (!locator.isRegistered<EventsRepository>() ||
        !locator.isRegistered<AnnouncementsRepository>()) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<List<Widget>>(
      future: _future,
      builder: (context, snap) =>
          Column(children: snap.data ?? const <Widget>[]),
    );
  }

  Future<List<Widget>> _load(BuildContext context) async {
    if (!locator.isRegistered<EventsRepository>() ||
        !locator.isRegistered<AnnouncementsRepository>()) {
      return const [];
    }
    final c = context.mtColors;
    final events = await locator<EventsRepository>().getEvents();
    final notes = await locator<AnnouncementsRepository>().getAnnouncements();
    if (!context.mounted) return const [];
    final now = locator.isRegistered<Clock>()
        ? locator<Clock>()()
        : DateTime.now();
    final rows = <Widget>[];
    events.when((list) {
      final next = list.where((e) => e.startsAt.isAfter(now)).toList();
      if (next.isEmpty) return;
      final e = next.first;
      rows.add(
        MtActionTile(
          title: e.title,
          subtitle: [
            '${e.startsAt.hour.toString().padLeft(2, '0')}:${e.startsAt.minute.toString().padLeft(2, '0')}',
            ?e.location,
          ].join(' · '),
          onTap: () {},
          leading: SizedBox(
            width: 44,
            child: Column(
              children: [
                Text(
                  MtFormat.dayMonth(
                    context,
                    e.startsAt,
                  ).split(RegExp(r'[\s ]')).last.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
                Text(
                  '${e.startsAt.day}',
                  style: TextStyle(
                    fontSize: MtFontSize.lg,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }, (_) {});
    notes.when((list) {
      final visible = list.where((a) => !a.boardOnly).toList();
      if (visible.isEmpty) return;
      final a = visible.first;
      rows.add(Divider(color: c.line));
      rows.add(
        MtActionTile(
          title: a.title,
          subtitle: context.l10n.homeNoticeMeta(
            MtFormat.dayMonth(context, a.publishedAt),
          ),
          icon: Icons.notifications,
          onTap: () {},
        ),
      );
    }, (_) {});
    return rows;
  }
}
