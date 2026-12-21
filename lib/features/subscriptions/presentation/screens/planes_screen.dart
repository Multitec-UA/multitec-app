import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/components/updated_at.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_service_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/planes/planes_next_up.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/planes/planes_page_head.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/planes/planes_upcoming_charges.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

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
              PlanesPageHead(title: l10n.plTitle, lede: l10n.plLede),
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
            final charges = PlanesUpcomingCharges(
              claude: claude,
              membership: membership,
              now: now,
            );
            final nextUp = widget.showNextUp
                ? PlanesNextUp(
                    clock: widget.clock,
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
            final hasCharges = PlanesUpcomingCharges.hasRows(
              claude,
              membership,
            );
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
                PlanesUpcomingCharges(
                  claude: claude,
                  membership: membership,
                  now: now,
                  first: true,
                ),
                if (widget.showNextUp)
                  PlanesNextUp(
                    clock: widget.clock,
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
