import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/components/updated_at.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/widgets/services/cloud_apps_sheet.dart';
import 'package:multitec_app/features/services/presentation/widgets/services/service_catalogue.dart';
import 'package:multitec_app/features/services/presentation/widgets/services/services_desktop_grid.dart';
import 'package:multitec_app/features/services/presentation/widgets/services/services_head.dart';
import 'package:multitec_app/features/services/presentation/widgets/services/services_subscriptions.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';

export 'package:multitec_app/features/services/presentation/widgets/services/service_catalogue.dart'
    show MtFormatNumbers, ServiceGroup, ServiceSpec, serviceCatalogue;

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    required this.claudeNav,
    required this.onMinecraft,
    this.onFee,
    this.clock = DateTime.now,
    this.showCloud = Environment.cloudEnabled,
    super.key,
  });

  /// Cloud (Autodespliegue) row, off unless the build switches it on (S-3).
  final bool showCloud;
  final ClaudeNav claudeNav;
  final VoidCallback onMinecraft;
  final VoidCallback? onFee;
  final Clock clock;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  /// Cloud only with `MT_CLOUD`. In a release build this folds to the
  /// constant, so the compiler drops the Cloud row and its texts entirely;
  /// [ServicesScreen.showCloud] only lets debug runs and tests turn it on.
  bool get _cloudOn =>
      Environment.cloudEnabled || (!kReleaseMode && widget.showCloud);

  ServiceGroup? _filter;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ServicesCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  (String, String?, bool) _texts(
    AppLocalizations l10n,
    ServicesState s,
    String id,
  ) => serviceTexts(context, l10n, s, id);

  /// Every service this member can see: in-app ones always, the rest only
  /// when the server sent its link (so no dead row), the board only for the
  /// board.
  List<(ServiceSpec, QuickLink?)> _visible(ServicesState s, bool isBoard) {
    final byId = {for (final l in s.links) l.id: l};
    return [
      for (final spec in serviceCatalogue)
        if ((spec.group != ServiceGroup.board || isBoard) &&
            (spec.insideApp || byId.containsKey(spec.id)))
          (spec, byId[spec.id]),
    ];
  }

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[áà]'), 'a')
      .replaceAll(RegExp('[éè]'), 'e')
      .replaceAll(RegExp('[íì]'), 'i')
      .replaceAll(RegExp('[óò]'), 'o')
      .replaceAll(RegExp('[úùü]'), 'u');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ServicesCubit>();
    final subs = context.watch<SubscriptionsCubit>().state;
    final desktop = context.isDesktop;
    final wide = context.isDesktopWide;
    return BlocBuilder<ServicesCubit, ServicesState>(
      builder: (context, s) {
        final now = widget.clock();
        final isBoard = subs.profile?.role.isBoard ?? false;
        final visible = _visible(s, isBoard);
        final q = _fold(s.query.trim());
        final items = [
          for (final (spec, link) in visible)
            if (q.isEmpty ||
                _fold(
                  '${_texts(l10n, s, spec.id).$1} '
                  '${_texts(l10n, s, spec.id).$2 ?? ''}',
                ).contains(q))
              (spec, link),
        ];
        // The count is only known once the list is in (R2-7).
        final search = MtSearchField(
          hint: s.hasData ? l10n.svSearch(visible.length) : l10n.svSearchPlain,
          onChanged: cubit.setQuery,
        );
        Widget group(ServiceGroup g, String title, {double top = 24}) {
          final rows = items.where((e) => e.$1.group == g).toList();
          final cloud = g == ServiceGroup.multitec && _cloudOn && q.isEmpty;
          if (rows.isEmpty && !cloud) return const SizedBox.shrink();
          return MtGroup(
            title: title,
            count: rows.length + (cloud ? 1 : 0),
            top: top,
            children: [
              for (var i = 0; i < rows.length; i++)
                _row(
                  context,
                  s,
                  rows[i].$1,
                  rows[i].$2,
                  i == rows.length - 1 && !cloud,
                  oneLine: desktop,
                ),
              if (cloud)
                MtListRow(
                  leading: const MtHexIcon(Icons.cloud),
                  title: 'Cloud',
                  subtitle: l10n.servicesCloudApps(s.apps.length),
                  last: true,
                  onTap: () => showCloudApps(context, s),
                ),
            ],
          );
        }

        bool show(ServiceGroup g) => _filter == null || _filter == g;
        // Desktop: each group is the first of its grid column or follows
        // another one 24 below; the column tops line up at 0.
        final gTop = desktop ? 0.0 : 24.0;
        final multitec = show(ServiceGroup.multitec)
            ? group(ServiceGroup.multitec, l10n.svGroupMultitec, top: gTop)
            : null;
        final google = show(ServiceGroup.google)
            ? group(ServiceGroup.google, l10n.svGroupGoogle, top: gTop)
            : null;
        final community = show(ServiceGroup.community)
            ? group(ServiceGroup.community, l10n.svGroupCommunity, top: gTop)
            : null;
        // The board's chip exists only on a desktop (DESKTOP.md §7).
        final board =
            isBoard &&
                (_filter == null || (desktop && _filter == ServiceGroup.board))
            ? group(ServiceGroup.board, l10n.svGroupBoard, top: gTop)
            : null;
        final subscriptions = q.isEmpty
            ? (desktop
                  ? ServicesDesktopSubscriptions(
                      subs: subs,
                      claudeNav: widget.claudeNav,
                      onFee: widget.onFee,
                    )
                  : ServicesSubscriptions(
                      subs: subs,
                      claudeNav: widget.claudeNav,
                      onFee: widget.onFee,
                    ))
            : const SizedBox.shrink();
        int count(ServiceGroup g) =>
            visible.where((e) => e.$1.group == g).length;
        final chips = MtChips<ServiceGroup?>(
          options: [
            (null, l10n.svAll),
            (ServiceGroup.multitec, l10n.svChipMultitec),
            (ServiceGroup.google, l10n.svChipGoogle),
            (ServiceGroup.community, l10n.svChipCommunity),
            if (desktop && isBoard) (ServiceGroup.board, l10n.navBoard),
          ],
          // Counts on a desktop only (DESKTOP.md §7, DK1-12).
          counts: desktop && s.hasData
              ? {
                  null: visible.length,
                  for (final g in ServiceGroup.values) g: count(g),
                }
              : null,
          selected: _filter,
          onSelected: (g) => setState(() => _filter = g),
        );
        final body = <Widget>[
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
          else if (q.isNotEmpty && items.isEmpty)
            MtEmptyState(title: l10n.svNoResults, icon: Icons.search_off)
          else if (!desktop) ...[
            subscriptions,
            ?multitec,
            ?google,
            ?community,
            ?board,
          ] else
            ServicesDesktopGrid(
              wide: wide,
              subscriptions: subscriptions,
              multitec: multitec,
              google: google,
              community: community,
              board: board,
            ),
        ];
        if (desktop) {
          return MtDesktopPage(
            head: MtPageHead(
              title: l10n.svTitle,
              lede: l10n.svLede,
              actions: s.isError ? null : SizedBox(width: 360, child: search),
              below: s.isError ? null : chips,
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: body,
            ),
            footer: UpdatedAt(lastUpdated: s.lastUpdated, now: now),
          );
        }
        final head = desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: ServicesHead(l10n.svTitle, l10n.svLede)),
                  if (!s.isError) ...[
                    const SizedBox(width: 24),
                    SizedBox(width: 360, child: search),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ServicesHead(l10n.svTitle, null),
                  // Nothing to search or filter in a list that failed.
                  if (!s.isError) ...[search, const SizedBox(height: 4), chips],
                ],
              );
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: wide
                ? const EdgeInsets.fromLTRB(48, 24, 48, 48)
                : desktop
                ? const EdgeInsets.fromLTRB(32, 24, 32, 48)
                : const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: desktop ? 1040 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      head,
                      ...body,
                      UpdatedAt(lastUpdated: s.lastUpdated, now: now),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(
    BuildContext context,
    ServicesState s,
    ServiceSpec spec,
    QuickLink? link,
    bool last, {
    bool oneLine = false,
  }) {
    final (title, sub, live) = _texts(context.l10n, s, spec.id);
    return MtListRow(
      oneLine: oneLine,
      leading: MtHexIcon(spec.icon),
      title: title,
      subtitle: sub,
      subtitleLive: live,
      trail: spec.insideApp ? MtRowTrail.inApp : MtRowTrail.external,
      last: last,
      onTap: spec.insideApp
          ? widget.onMinecraft
          : link == null
          ? null
          : () => openExternal(context, link.url),
    );
  }
}
