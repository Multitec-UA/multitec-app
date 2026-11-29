import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/widgets/link_tile.dart';
import 'package:multitec_app/features/services/presentation/widgets/service_card.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// Mockup 12: what can I use. Native cards, community rows, searchable
/// directory with favourites.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    required this.onClaude,
    required this.onMinecraft,
    this.clock = DateTime.now,
    this.showCloud = Environment.cloudEnabled,
    super.key,
  });

  final void Function(ClaudeSeat? seat) onClaude;
  final VoidCallback onMinecraft;
  final Clock clock;

  /// Cloud (Autodespliegue) card, off unless the build switches it on.
  final bool showCloud;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ServicesCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  QuickLink? _link(ServicesState s, String id) =>
      s.links.where((l) => l.id == id).firstOrNull;

  void _open(BuildContext context, QuickLink? l) {
    if (l != null) openExternal(context, l.url);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final cubit = context.read<ServicesCubit>();
    final subs = context.watch<SubscriptionsCubit>().state;
    return BlocBuilder<ServicesCubit, ServicesState>(
      builder: (context, s) {
        final now = widget.clock();
        final isBoard = subs.profile?.role.isBoard ?? false;
        // Community rows and Info hub have their own block above.
        const shownAbove = {'discord', 'drive', 'library', 'infohub'};
        final directory = s.links
            .where(
              (l) =>
                  (isBoard || l.category != QuickLinkCategory.board) &&
                  !shownAbove.contains(l.id),
            )
            .toList();
        final results = s.matches
            .where((l) => isBoard || l.category != QuickLinkCategory.board)
            .toList();
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              MtPageTitle(l10n.navServices),
              MtSearchField(
                hint: l10n.servicesSearchHint(directory.length),
                onChanged: cubit.setQuery,
              ),
              const SizedBox(height: 16),
              if (s.isStale) ...[
                MtOfflineBanner(
                  age: now.difference(s.lastUpdated!),
                  onRetry: cubit.load,
                ),
                const SizedBox(height: 12),
              ],
              if (s.isLoading || s.status.isInitial)
                const MtSkeleton(height: 300, radius: 14)
              else if (s.isError)
                MtEmptyState(
                  title: l10n.errorCardTitle,
                  body: l10n.errorCardBody,
                  icon: Icons.cloud_off_rounded,
                  actionLabel: l10n.retry,
                  onAction: cubit.load,
                )
              else if (s.searching) ...[
                if (results.isEmpty)
                  MtEmptyState(
                    title: l10n.servicesNoResults,
                    icon: Icons.search_off,
                  )
                else
                  for (final l in results) ...[
                    LinkTile(
                      link: l,
                      onOpen: () => _open(context, l),
                      onFavourite: () => cubit.toggleFavourite(l.id),
                    ),
                    Divider(height: 1, color: c.line),
                  ],
              ] else ...[
                _cards(context, s, subs),
                const SizedBox(height: 12),
                MtActionTile(
                  icon: Icons.info_outline,
                  title: l10n.servicesInfoHub,
                  subtitle: l10n.servicesInfoHubSub,
                  onTap: () => _open(context, _link(s, 'infohub')),
                ),
                const SizedBox(height: 8),
                MtSectionHeader(l10n.servicesCommunity),
                MtActionTile(
                  icon: Icons.groups_outlined,
                  title: 'Discord',
                  subtitle: l10n.servicesDiscordOnline(
                    s.highlights?.discordOnline ?? 0,
                  ),
                  onTap: () => _open(context, _link(s, 'discord')),
                ),
                Divider(height: 1, color: c.line),
                MtActionTile(
                  icon: Icons.folder_open,
                  title: l10n.servicesDriveNews,
                  subtitle: l10n.servicesDriveNewsSub(
                    s.highlights?.driveNewDocs ?? 0,
                  ),
                  onTap: () => _open(context, _link(s, 'drive')),
                ),
                if (s.favourites.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  MtSectionHeader(l10n.servicesFavourites),
                  for (final l in s.favourites) ...[
                    LinkTile(
                      link: l,
                      onOpen: () => _open(context, l),
                      onFavourite: () => cubit.toggleFavourite(l.id),
                    ),
                    Divider(height: 1, color: c.line),
                  ],
                ],
                const SizedBox(height: 16),
                MtSectionHeader(l10n.servicesDirectory),
                for (final l in directory.where((l) => !l.favourite)) ...[
                  LinkTile(
                    link: l,
                    onOpen: () => _open(context, l),
                    onFavourite: () => cubit.toggleFavourite(l.id),
                  ),
                  Divider(height: 1, color: c.line),
                ],
              ],
              UpdatedAt(lastUpdated: s.lastUpdated, now: now),
            ],
          ),
        );
      },
    );
  }

  Widget _cards(
    BuildContext context,
    ServicesState s,
    SubscriptionsState subs,
  ) {
    final l10n = context.l10n;
    final seat = subs.seat;
    final seatCard = ServiceCard(
      icon: Icons.star_rounded,
      title: 'Claude Team',
      subtitle: switch (seat?.tier) {
        ClaudeTier.premium => l10n.servicesClaudeSeat(l10n.seatTierPremium),
        ClaudeTier.standard when seat!.state.hasSeat => l10n.servicesClaudeSeat(
          l10n.seatTierStandard,
        ),
        // Unknown is not "no seat": say it could not be read.
        _ when subs.seatMissing => l10n.errorCardTitle,
        _ when seat == null => '',
        _ => l10n.servicesClaudeNone,
      },
      status: seat == null
          ? null
          : switch (seat.state) {
              ClaudeSeatState.active => l10n.seatStatusActive,
              ClaudeSeatState.requested => l10n.seatStatusRequested,
              ClaudeSeatState.paymentFailed => l10n.seatStatusFailed,
              ClaudeSeatState.cancelling => l10n.seatStatusCancelling,
              _ => null,
            },
      statusTone: seat?.state == ClaudeSeatState.paymentFailed
          ? MtTone.alarm
          : MtTone.neutral,
      onTap: subs.seatMissing
          ? context.read<SubscriptionsCubit>().load
          : () => widget.onClaude(seat),
    );
    final apps = s.apps;
    final cloud = ServiceCard(
      icon: Icons.cloud,
      title: 'Cloud',
      subtitle: l10n.servicesCloudApps(apps.length),
      status: apps.isEmpty ? null : l10n.statusOnline,
      onTap: () => _showApps(context, apps),
    );
    final mc = s.minecraft;
    final minecraft = ServiceCard(
      icon: Icons.view_in_ar_outlined,
      title: 'Minecraft',
      subtitle: l10n.servicesMinecraftPlayers(mc?.playersOnline ?? 0),
      status: mc == null
          ? null
          : (mc.online ? l10n.statusOnline : l10n.statusOffline),
      statusTone: mc != null && !mc.online ? MtTone.alarm : MtTone.neutral,
      onTap: widget.onMinecraft,
    );
    final library = ServiceCard(
      icon: Icons.menu_book_outlined,
      title: l10n.servicesLibrary,
      subtitle: l10n.servicesLibraryBooks(s.highlights?.libraryBooks ?? 0),
      onTap: () => _open(context, _link(s, 'library')),
    );
    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );
    if (!widget.showCloud) {
      return Column(
        children: [
          row(seatCard, minecraft),
          const SizedBox(height: 12),
          library,
        ],
      );
    }
    return Column(
      children: [
        row(seatCard, cloud),
        const SizedBox(height: 12),
        row(minecraft, library),
      ],
    );
  }

  void _showApps(BuildContext context, List<CloudApp> apps) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            MtSectionHeader(l10n.servicesCloudTitle),
            if (apps.isEmpty) Text(l10n.servicesCloudNone),
            for (final a in apps)
              MtActionTile(
                icon: Icons.cloud_outlined,
                title: a.name,
                subtitle: switch (a.status) {
                  CloudAppStatus.running => l10n.statusOnline,
                  CloudAppStatus.deploying => l10n.statusDeploying,
                  CloudAppStatus.stopped => l10n.statusStopped,
                  CloudAppStatus.failed => l10n.statusFailed,
                },
                external: true,
                onTap: () => openExternal(ctx, a.url),
              ),
          ],
        ),
      ),
    );
  }
}
