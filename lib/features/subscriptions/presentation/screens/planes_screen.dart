import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_parts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// First tab (v2 mockups 01 to 06 and 13): the fee, the Claude band, the
/// upcoming charges, the next event and the latest notice. Two columns from
/// 1024 px.
class PlanesScreen extends StatefulWidget {
  const PlanesScreen({
    required this.nav,
    required this.claudeNav,
    this.clock = DateTime.now,
    this.showNextUp = true,
    this.onEvent,
    this.onAnnouncement,
    this.onAgenda,
    this.onNotices,
    this.offline = false,
    super.key,
  });

  final PlanesNavigation nav;

  /// Where the Claude band's buttons lead. Required: a route that forgot it
  /// left "Gestionar" doing nothing on the home tab (R4-functional 1).
  final ClaudeNav claudeNav;
  final Clock clock;
  final bool showNextUp;
  final void Function(String eventId)? onEvent;
  final void Function(Announcement announcement)? onAnnouncement;
  final VoidCallback? onAgenda;
  final VoidCallback? onNotices;

  /// Old data on screen because the refresh failed: buttons are off.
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
    final width = MediaQuery.sizeOf(context).width;
    final desktop = context.isDesktop;
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
          builder: (context, state) {
            final now = widget.clock();
            final offline = state.isStale || widget.offline;
            final claude = state.claude;
            final claudeNav = widget.claudeNav;

            final failed = claude?.pastDue;
            final top = <Widget>[
              _PageHead(title: l10n.plTitle, lede: l10n.plLede),
              if (state.isStale) ...[
                MtOfflineBanner(
                  age: state.lastUpdated == null
                      ? null
                      : now.difference(state.lastUpdated!),
                  onRetry: cubit.load,
                ),
                const SizedBox(height: 12),
              ],
            ];
            final head = MtPageHead(title: l10n.plTitle, lede: l10n.plLede);
            final banner = <Widget>[
              if (state.isStale) ...[
                MtOfflineBanner(
                  age: state.lastUpdated == null
                      ? null
                      : now.difference(state.lastUpdated!),
                  onRetry: cubit.load,
                ),
                const SizedBox(height: 24),
              ],
            ];
            if (!state.isReady && desktop) {
              return MtDesktopPage(
                head: head,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...banner,
                    if (state.isError)
                      MtEmptyState(
                        title: l10n.errorCardTitle,
                        body: l10n.errorCardBody,
                        icon: Icons.cloud_off_rounded,
                        actionLabel: l10n.retry,
                        onAction: cubit.load,
                      )
                    else
                      const SubscriptionsSkeleton(),
                  ],
                ),
              );
            }
            if (!state.isReady) {
              return ListView(
                padding: _padding(width),
                children: [
                  ...top,
                  if (state.isError)
                    MtEmptyState(
                      title: l10n.errorCardTitle,
                      body: l10n.errorCardBody,
                      icon: Icons.cloud_off_rounded,
                      actionLabel: l10n.retry,
                      onAction: cubit.load,
                    )
                  else
                    const SubscriptionsSkeleton(),
                ],
              );
            }
            final membership = state.membership!;
            final isMember = state.profile?.role.isMember ?? true;
            final subscriptions = <Widget>[
              if (failed != null) ...[
                ClaudeFailedAlarm(
                  account: failed,
                  onChangeCard: offline
                      ? null
                      : () => claudeNav.portal(failed.id),
                ),
                const SizedBox(height: 12),
              ],
              FeeSubscriptionCard(
                membership: membership,
                now: now,
                nav: widget.nav,
                offline: offline,
                v2: true,
              ),
              const SizedBox(height: 12),
              ClaudeBand(
                claude: claude,
                nav: claudeNav,
                isMember: isMember,
                offline: offline,
                failed: state.claudeMissing,
                onRetry: cubit.load,
              ),
            ];
            final charges = _UpcomingCharges(
              claude: claude,
              membership: membership,
              now: now,
            );
            final nextUp = widget.showNextUp
                ? _NextUp(
                    onEvent: widget.onEvent,
                    onAnnouncement: widget.onAnnouncement,
                    onAgenda: widget.onAgenda,
                    onNotices: widget.onNotices,
                  )
                : const SizedBox.shrink();
            final updated = UpdatedAt(lastUpdated: state.lastUpdated, now: now);

            if (!desktop) {
              return RefreshIndicator(
                onRefresh: cubit.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: _padding(width),
                  children: [
                    ...top,
                    ...subscriptions,
                    charges,
                    nextUp,
                    updated,
                  ],
                ),
              );
            }
            // Desktop (DESKTOP.md §7, mockup 01): two columns, 7/5 from
            // 1440 and 6/6 below. Each column starts with its own section
            // title, so their tops line up with no offset (DK1-4), and the
            // charges stay on the right at every width.
            final hasCharges = _UpcomingCharges.hasRows(claude, membership);
            final left = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MtSectionTitle(l10n.plYourPlans, top: 0),
                if (failed != null) ...[
                  ClaudeFailedAlarm(
                    account: failed,
                    onChangeCard: offline
                        ? null
                        : () => claudeNav.portal(failed.id),
                  ),
                  const SizedBox(height: 12),
                ],
                FeeSubscriptionCard(
                  membership: membership,
                  now: now,
                  nav: widget.nav,
                  offline: offline,
                  v2: true,
                ),
                const SizedBox(height: 24),
                ClaudeBand(
                  claude: claude,
                  nav: claudeNav,
                  isMember: isMember,
                  offline: offline,
                  failed: state.claudeMissing,
                  onRetry: cubit.load,
                ),
              ],
            );
            final right = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _UpcomingCharges(
                  claude: claude,
                  membership: membership,
                  now: now,
                  first: true,
                ),
                if (widget.showNextUp)
                  _NextUp(
                    onEvent: widget.onEvent,
                    onAnnouncement: widget.onAnnouncement,
                    onAgenda: widget.onAgenda,
                    onNotices: widget.onNotices,
                    first: !hasCharges,
                  ),
              ],
            );
            return MtDesktopPage(
              head: head,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...banner,
                  MtGrid(
                    spans: context.isDesktopWide ? const [7, 5] : const [6, 6],
                    children: [left, right],
                  ),
                ],
              ),
              footer: updated,
            );
          },
        ),
      ),
    );
  }
}

EdgeInsets _padding(double width) => const EdgeInsets.fromLTRB(16, 8, 16, 24);

class _PageHead extends StatelessWidget {
  const _PageHead({required this.title, required this.lede});

  final String title;
  final String lede;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.lg,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: 0.5,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lede,
            style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
          ),
        ],
      ),
    );
  }
}

/// "Próximos cobros": one row per Claude account and date (a failed charge
/// first, in red) and the fee's renewal; sorted by date.
class _UpcomingCharges extends StatelessWidget {
  const _UpcomingCharges({
    required this.claude,
    required this.membership,
    required this.now,
    this.first = false,
  });

  final ClaudeAccounts? claude;
  final MembershipSubscription membership;
  final DateTime now;

  /// First section of a desktop column: no space above its title.
  final bool first;

  /// Whether there is any charge to show.
  static bool hasRows(ClaudeAccounts? claude, MembershipSubscription m) {
    final c = claude;
    if (c != null && c.upcoming.any((u) => c.byId(u.accountId) != null)) {
      return true;
    }
    return m.autoRenew &&
        m.paidUntil != null &&
        m.state == MembershipState.active;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows =
        <
          ({
            DateTime date,
            Widget Function({required bool last}) build,
            bool due,
          })
        >[];
    final c = claude;
    if (c != null) {
      for (final u in c.upcoming) {
        final a = c.byId(u.accountId);
        if (a == null) continue;
        rows.add((
          date: u.date,
          due: u.due,
          build: ({required last}) => MtChargeRow(
            date: u.date,
            due: u.due,
            last: last,
            title: u.due
                ? l10n.plChargeDue(context.tierWord(a.tier))
                : context.tierName(a.tier),
            subtitle: u.due
                ? l10n.plChargeDueSub
                : a.workspace.chargeDay == null
                ? a.workspace.name
                : l10n.plChargeThen(
                    a.workspace.name,
                    '${a.workspace.chargeDay}',
                  ),
            amountCents: u.amountCents,
          ),
        ));
      }
    }
    final until = membership.paidUntil;
    if (membership.autoRenew &&
        until != null &&
        membership.state == MembershipState.active) {
      rows.add((
        date: until,
        due: false,
        build: ({required last}) => MtChargeRow(
          date: until,
          last: last,
          title: l10n.plFeeTitle,
          subtitle: l10n.plFeeRenewal('${until.year}'),
          amountCents: membership.amountCents,
        ),
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    rows.sort((a, b) {
      if (a.due != b.due) return a.due ? -1 : 1;
      return a.date.compareTo(b.date);
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MtSectionTitle(l10n.plUpcoming, top: first ? 0 : 32),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                rows[i].build(last: i == rows.length - 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Próximo evento" (link Agenda) and "Último aviso" (link Todos), each with
/// its own skeleton while loading and an inline empty row.
class _NextUp extends StatefulWidget {
  const _NextUp({
    this.onEvent,
    this.onAnnouncement,
    this.onAgenda,
    this.onNotices,
    this.first = false,
  });

  final void Function(String eventId)? onEvent;
  final void Function(Announcement announcement)? onAnnouncement;
  final VoidCallback? onAgenda;
  final VoidCallback? onNotices;

  /// First section of a desktop column: no space above its first title.
  final bool first;

  @override
  State<_NextUp> createState() => _NextUpState();
}

class _NextUpState extends State<_NextUp> {
  Future<MtEvent?>? _event;
  Future<Announcement?>? _notice;

  @override
  void initState() {
    super.initState();
    if (locator.isRegistered<EventsRepository>()) {
      _event = _loadEvent();
    }
    if (locator.isRegistered<AnnouncementsRepository>()) {
      _notice = _loadNotice();
    }
  }

  Future<MtEvent?> _loadEvent() async {
    final now = locator.isRegistered<Clock>()
        ? locator<Clock>()()
        : DateTime.now();
    final r = await locator<EventsRepository>().getEvents();
    return r.when(
      (list) => upcomingEvents(
        list.where((e) => !e.dateUnconfirmed),
        now,
      ).firstOrNull,
      (_) => null,
    );
  }

  Future<Announcement?> _loadNotice() async {
    final r = await locator<AnnouncementsRepository>().getAnnouncements();
    return r.when(
      (list) => list.where((a) => !a.boardOnly).firstOrNull,
      (_) => null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_event != null)
          FutureBuilder<MtEvent?>(
            future: _event,
            builder: (context, snap) {
              final done = snap.connectionState == ConnectionState.done;
              final e = snap.data;
              if (done && e == null) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MtSectionTitle(
                    l10n.homeNextEventTitle,
                    top: widget.first ? 0 : 32,
                    linkLabel: widget.onAgenda == null ? null : l10n.plAgenda,
                    onLink: widget.onAgenda,
                  ),
                  if (e == null)
                    const _EventSkeleton()
                  else
                    _EventCompact(
                      event: e,
                      onTap: () => widget.onEvent?.call(e.id),
                    ),
                ],
              );
            },
          ),
        if (_notice != null)
          FutureBuilder<Announcement?>(
            future: _notice,
            builder: (context, snap) {
              final done = snap.connectionState == ConnectionState.done;
              final a = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MtSectionTitle(
                    l10n.homeLatestNoticeTitle,
                    // First on the column only when there is no event.
                    top: widget.first && _event == null ? 0 : 32,
                    linkLabel: widget.onNotices == null ? null : l10n.plAll,
                    onLink: widget.onNotices,
                  ),
                  MtBox(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: !done
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: MtSkeleton(height: 36),
                          )
                        : a == null
                        ? MtListRow(
                            title: l10n.plNoNotices,
                            subtitle: l10n.plNoNoticesSub,
                            trail: MtRowTrail.none,
                            last: true,
                          )
                        : MtListRow(
                            leading: const MtHexIcon(Icons.notifications),
                            title: a.title,
                            subtitle: l10n.homeNoticeMeta(
                              MtFormat.dayMonth(context, a.publishedAt),
                            ),
                            last: true,
                            onTap: () => widget.onAnnouncement?.call(a),
                          ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}

/// Compact event card: photo left (104 wide), when, title, place, link.
class _EventCompact extends StatelessWidget {
  const _EventCompact({required this.event, required this.onTap});

  final MtEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final e = event;
    final when = eventCompactWhen(context, e);
    return MtFocusRing(
      radius: context.mtShape.radiusXl,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: context.mtShape.radiusXl,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.inkRaised,
              borderRadius: context.mtShape.radiusXl,
              border: Border.all(color: c.line),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 104,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 112),
                      child: ExcludeSemantics(
                        child: Image(
                          image: e.imageUrl != null
                              ? NetworkImage(e.imageUrl.toString())
                                    as ImageProvider
                              : AssetImage(eventPhotoAsset(e.category)),
                          fit: BoxFit.cover,
                          // DK1-16: a grey box of the photo's size until it
                          // loads, never an empty slot.
                          frameBuilder: (_, child, frame, sync) =>
                              frame == null && !sync
                              ? ColoredBox(color: c.sunkenFill)
                              : child,
                          errorBuilder: (_, _, _) => Image.asset(
                            eventPhotoAsset(e.category),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            when.toUpperCase(),
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: c.accent,
                            ),
                          ),
                          Text(
                            e.title,
                            style: TextStyle(
                              fontSize: MtFontSize.base,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: c.text,
                            ),
                          ),
                          if (e.location != null)
                            Text(
                              e.location!,
                              style: TextStyle(
                                fontSize: MtFontSize.sm,
                                color: c.textDim,
                              ),
                            ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.plSeeEvent,
                            style: TextStyle(
                              fontSize: MtFontSize.sm,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EventSkeleton extends StatelessWidget {
  const _EventSkeleton();

  @override
  Widget build(BuildContext context) => const MtBox(
    padding: EdgeInsets.zero,
    child: Row(
      children: [
        SizedBox(width: 104, height: 112, child: MtSkeleton(height: 112)),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MtSkeleton(width: 90, height: 12),
              SizedBox(height: 8),
              MtSkeleton(width: 160, height: 12),
              SizedBox(height: 8),
              MtSkeleton(width: 120, height: 12),
            ],
          ),
        ),
      ],
    ),
  );
}
