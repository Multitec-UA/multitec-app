import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/updated_at.dart';

/// The sections of Servicios (S-5). "Tus suscripciones" is always first and
/// "Junta" (board only) always last; the chips filter the three long ones.
enum ServiceGroup { multitec, google, community, board }

/// One service the app knows: its section, icon and whether it opens a
/// screen of the app. Names and descriptions are the app's own (ARB), so a
/// Spanish UI never shows an English text from the server; the server only
/// says which ids exist, their URLs and live status.
class ServiceSpec {
  const ServiceSpec(this.id, this.group, this.icon, {this.insideApp = false});

  final String id;
  final ServiceGroup group;
  final IconData icon;
  final bool insideApp;
}

const List<ServiceSpec> serviceCatalogue = [
  ServiceSpec(
    'minecraft',
    ServiceGroup.multitec,
    Icons.view_in_ar_outlined,
    insideApp: true,
  ),
  ServiceSpec('books', ServiceGroup.multitec, Icons.menu_book),
  ServiceSpec('info', ServiceGroup.multitec, Icons.description),
  ServiceSpec('portal', ServiceGroup.multitec, Icons.space_dashboard_outlined),
  ServiceSpec('mail', ServiceGroup.google, Icons.mail),
  ServiceSpec('calendar', ServiceGroup.google, Icons.calendar_month),
  ServiceSpec('drive', ServiceGroup.google, Icons.add_to_drive),
  ServiceSpec('chat', ServiceGroup.google, Icons.chat),
  ServiceSpec('directory', ServiceGroup.google, Icons.contact_page),
  ServiceSpec('discord', ServiceGroup.community, Icons.sports_esports),
  ServiceSpec('web', ServiceGroup.community, Icons.public),
  ServiceSpec('claude-board', ServiceGroup.board, Icons.table_chart),
  ServiceSpec('cms', ServiceGroup.board, Icons.edit),
];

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
  ) {
    final mc = s.minecraft;
    final books = s.highlights?.libraryBooks ?? 0;
    final discord = s.highlights?.discordOnline ?? 0;
    return switch (id) {
      'minecraft' => (
        'Minecraft',
        mc == null
            ? l10n.svMinecraftSub
            : mc.online
            ? l10n.svMinecraftOnline('${mc.playersOnline}')
            : l10n.svMinecraftOffline,
        mc != null,
      ),
      'books' => (
        l10n.svLibraryTitle,
        books > 0
            ? l10n.svBooksCount(
                MtFormatNumbers.grouped(Localizations.localeOf(context), books),
              )
            : l10n.svBooksSub,
        false,
      ),
      'info' => (l10n.svInfoTitle, l10n.svInfoSub, false),
      'portal' => (l10n.svPortalTitle, l10n.svPortalSub, false),
      'mail' => (l10n.svMailTitle, l10n.svMailSub, false),
      'calendar' => (l10n.svCalendarTitle, l10n.svCalendarSub, false),
      'drive' => (l10n.svDriveTitle, l10n.svDriveSub, false),
      'chat' => (l10n.svChatTitle, l10n.svChatSub, false),
      'directory' => (l10n.svDirectoryTitle, l10n.svDirectorySub, false),
      // A live count only above zero (D1 finding 19).
      'discord' => (
        'Discord',
        discord > 0 ? l10n.svDiscordOnline('$discord') : l10n.svDiscordSub,
        discord > 0,
      ),
      'web' => ('multitecua.com', l10n.svWebSub, false),
      'claude-board' => (l10n.svClaudeBoardTitle, l10n.svClaudeBoardSub, false),
      'cms' => (l10n.svCmsTitle, l10n.svCmsSub, false),
      _ => (id, null, false),
    };
  }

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
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= mtRailBreakpoint;
    final wide = width >= 1280;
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
                ),
              if (cloud)
                MtListRow(
                  leading: const MtHexIcon(Icons.cloud),
                  title: 'Cloud',
                  subtitle: l10n.servicesCloudApps(s.apps.length),
                  trail: MtRowTrail.inApp,
                  last: true,
                  onTap: () => _showApps(context, s),
                ),
            ],
          );
        }

        bool show(ServiceGroup g) => _filter == null || _filter == g;
        final multitec = show(ServiceGroup.multitec)
            ? group(ServiceGroup.multitec, l10n.svGroupMultitec)
            : null;
        final google = show(ServiceGroup.google)
            ? group(ServiceGroup.google, l10n.svGroupGoogle)
            : null;
        final community = show(ServiceGroup.community)
            ? group(ServiceGroup.community, l10n.svGroupCommunity)
            : null;
        final board = isBoard && _filter == null
            ? group(ServiceGroup.board, l10n.svGroupBoard)
            : null;
        final subscriptions = q.isEmpty
            ? _subscriptions(context, subs, now)
            : const SizedBox.shrink();
        final chips = MtChips<ServiceGroup?>(
          options: [
            (null, l10n.svAll),
            (ServiceGroup.multitec, l10n.svChipMultitec),
            (ServiceGroup.google, l10n.svChipGoogle),
            (ServiceGroup.community, l10n.svChipCommunity),
          ],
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
            _desktopGrid(
              wide: wide,
              subscriptions: subscriptions,
              multitec: multitec,
              google: google,
              community: community,
              board: board,
            ),
        ];
        final head = desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: _Head(l10n.svTitle, l10n.svLede)),
                  if (!s.isError) ...[
                    const SizedBox(width: 24),
                    SizedBox(width: 360, child: search),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Head(l10n.svTitle, null),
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

  Widget _desktopGrid({
    required bool wide,
    required Widget subscriptions,
    Widget? multitec,
    Widget? google,
    Widget? community,
    Widget? board,
  }) {
    Widget col(List<Widget?> w) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final x in w) ?x],
    );
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 115, child: subscriptions),
          const SizedBox(width: 24),
          Expanded(flex: 100, child: col([multitec, community])),
          const SizedBox(width: 24),
          Expanded(flex: 100, child: col([google, board])),
        ],
      );
    }
    // 1024 to 1279: two columns, then Google and Junta below, Junta last.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: subscriptions),
            const SizedBox(width: 24),
            Expanded(child: col([multitec, community])),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: col([google])),
            const SizedBox(width: 24),
            Expanded(child: col([board])),
          ],
        ),
      ],
    );
  }

  Widget _subscriptions(
    BuildContext context,
    SubscriptionsState subs,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final m = subs.membership;
    final isMember = subs.profile?.role.isMember ?? true;
    final active =
        m != null &&
        m.paidUntil != null &&
        (m.state == MembershipState.active ||
            m.state == MembershipState.noAutoRenew ||
            m.state == MembershipState.expiring);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(
              l10n.svGroupSubs.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.sm,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: context.mtColors.text,
              ),
            ),
          ),
        ),
        ClaudeServiceBand(
          claude: subs.claude,
          nav: widget.claudeNav,
          isMember: isMember,
          failed: subs.claudeMissing,
          onRetry: context.read<SubscriptionsCubit>().load,
        ),
        const SizedBox(height: 12),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MtListRow(
            leading: const MtHexIcon(Icons.euro),
            title: l10n.plFeeTitle,
            subtitle: active
                ? l10n.svFeeSub(MtFormat.date(context, m.paidUntil!))
                : (isMember ? null : l10n.svFeeSubNone),
            status: active ? MtStatusWord(l10n.clStateActive) : null,
            onTap: widget.onFee,
            last: true,
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    ServicesState s,
    ServiceSpec spec,
    QuickLink? link,
    bool last,
  ) {
    final (title, sub, live) = _texts(context.l10n, s, spec.id);
    return MtListRow(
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

void _showApps(BuildContext context, ServicesState s) {
  final l10n = context.l10n;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          MtSectionTitle(l10n.servicesCloudTitle, top: 0),
          if (s.apps.isEmpty) Text(l10n.servicesCloudNone),
          for (var i = 0; i < s.apps.length; i++)
            MtListRow(
              leading: const MtHexIcon(Icons.cloud_outlined),
              title: s.apps[i].name,
              trail: MtRowTrail.external,
              last: i == s.apps.length - 1,
              onTap: () => openExternal(ctx, s.apps[i].url),
            ),
        ],
      ),
    ),
  );
}

class _Head extends StatelessWidget {
  const _Head(this.title, this.lede);
  final String title;
  final String? lede;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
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
          if (lede != null) ...[
            const SizedBox(height: 4),
            Text(
              lede!,
              style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
            ),
          ],
        ],
      ),
    );
  }
}

/// "1.329" in Spanish, "1,329" in English.
abstract final class MtFormatNumbers {
  static String grouped(Locale locale, int n) {
    final sep = locale.languageCode == 'es' ? '.' : ',';
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(sep);
      b.write(s[i]);
    }
    return b.toString();
  }
}
