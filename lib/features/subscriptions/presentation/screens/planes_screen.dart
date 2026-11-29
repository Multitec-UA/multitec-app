import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// First tab: how are my two subscriptions (mockup 01A).
class PlanesScreen extends StatefulWidget {
  const PlanesScreen({
    required this.nav,
    this.clock = DateTime.now,
    this.showNextUp = true,
    this.onEvent,
    this.onAnnouncement,
    this.offline = false,
    super.key,
  });

  final PlanesNavigation nav;
  final Clock clock;
  final bool showNextUp;
  final void Function(String eventId)? onEvent;
  final void Function(Announcement announcement)? onAnnouncement;

  /// Old data on screen because the refresh failed: card buttons are off.
  final bool offline;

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
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: Text(
                        l10n.offlineActionsNote,
                        style: TextStyle(
                          fontSize: MtFontSize.sm,
                          color: context.mtColors.textDim,
                        ),
                      ),
                    ),
                  ],
                  if (state.isReady)
                    SubscriptionsOverview(
                      membership: state.membership!,
                      seat: state.seat,
                      onRetrySeat: cubit.load,
                      now: now,
                      nav: widget.nav,
                      isMember: state.profile?.role.isMember ?? true,
                      offline: state.isStale || widget.offline,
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
                  if (widget.showNextUp && state.isReady)
                    _NextUp(
                      onEvent: widget.onEvent,
                      onAnnouncement: widget.onAnnouncement,
                    ),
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

/// Next event and latest notice, each under its own title so it says what it
/// is at a glance. Nothing at all when there is neither.
class _NextUp extends StatefulWidget {
  const _NextUp({this.onEvent, this.onAnnouncement});

  final void Function(String eventId)? onEvent;
  final void Function(Announcement announcement)? onAnnouncement;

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
      final next = upcomingEvents(list, now);
      if (next.isEmpty) return;
      final e = next.first;
      rows.addAll([
        const SizedBox(height: 24),
        MtSectionHeader(context.l10n.homeNextEventTitle),
        MtActionTile(
          title: e.title,
          subtitle: [?eventCardWhen(context, e), ?e.location].join(' · '),
          onTap: () => widget.onEvent?.call(e.id),
          leading: SizedBox(
            width: 44,
            child: Column(
              children: [
                Text(
                  MtFormat.monthShort(context, e.startsAt).toUpperCase(),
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
      ]);
    }, (_) {});
    notes.when((list) {
      final visible = list.where((a) => !a.boardOnly).toList();
      if (visible.isEmpty) return;
      final a = visible.first;
      rows.addAll([
        const SizedBox(height: 24),
        MtSectionHeader(context.l10n.homeLatestNoticeTitle),
        MtActionTile(
          title: a.title,
          subtitle: context.l10n.homeNoticeMeta(
            MtFormat.dayMonth(context, a.publishedAt),
          ),
          icon: Icons.notifications,
          onTap: () => widget.onAnnouncement?.call(a),
        ),
      ]);
    }, (_) {});
    return rows;
  }
}
