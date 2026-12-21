import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/router/widgets/shell_top_bar.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_focus_ring.dart';
import 'package:multitec_app/features/me/presentation/widgets/photo_sheet.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

/// Branch index of the board tab; it only exists for the role junta.
const int boardBranchIndex = 4;

/// Tabs: Planes, Agenda, Servicios, Yo, plus Junta for the board.
class ScaffoldWithNestedNavigation extends StatefulWidget {
  const ScaffoldWithNestedNavigation({
    required this.navigationShell,
    this.onAvatarLongPress,
    this.simulateOffline = false,
    Key? key,
  }) : super(key: key ?? const ValueKey('ScaffoldWithNestedNavigation'));

  final StatefulNavigationShell navigationShell;

  /// Long-press on the phone's avatar: the hidden demo switch. Null (not
  /// even wired) in a real build.
  final void Function(BuildContext context)? onAvatarLongPress;

  /// Demo only (`?offline=1`): after the first load, the demo data fails
  /// every read and the profile loads again, to show the offline state.
  final bool simulateOffline;

  @override
  State<ScaffoldWithNestedNavigation> createState() =>
      _ScaffoldWithNestedNavigationState();
}

class _ScaffoldWithNestedNavigationState
    extends State<ScaffoldWithNestedNavigation> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  /// Desktop: where focus starts, before the rail in tab order. The page's
  /// route takes focus when it opens, so the first Tab went into the page
  /// and the rail came last (R4-desktop 11). Held here, the first Tab goes
  /// to the rail, then the page.
  final FocusNode _start = FocusNode(
    debugLabel: 'shell start',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _start.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focused = FocusManager.instance.primaryFocus;
      // Only while nothing in particular has focus (a scope, not a field).
      if (MediaQuery.sizeOf(context).width >= mtRailBreakpoint &&
          (focused == null || focused is FocusScopeNode)) {
        _start.requestFocus();
      }
    });
    // The role decides the tabs, so the profile loads with the shell.
    final cubit = context.read<SubscriptionsCubit>();
    // Demo only (`?offline=1`): the next refresh fails, to show the offline
    // state. No repository in a build with the real API.
    final demo = widget.simulateOffline
        ? context.read<DemoScenarioRepository?>()
        : null;
    if (cubit.state.status.isInitial) {
      cubit.load().then((_) {
        if (demo != null) {
          demo.simulateOffline();
          cubit.load();
        }
      });
    }
    final notifications = context.read<NotificationsCubit>();
    if (notifications.state.status.isInitial) notifications.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<SubscriptionsCubit, SubscriptionsState>(
      listenWhen: (a, b) => a.profile?.role.isBoard != b.profile?.role.isBoard,
      listener: (context, state) {
        final isBoard = state.profile?.role.isBoard ?? false;
        if (!isBoard && navigationShell.currentIndex == boardBranchIndex) {
          navigationShell.goBranch(0);
        }
      },
      builder: (context, state) {
        // On /board before the role is known (or when the profile failed),
        // keep the Junta item, so the bar lights Junta and not Yo
        // (R4-design 5). A loaded non-board role leaves for Planes above.
        final isBoard =
            (state.profile?.role.isBoard ?? false) ||
            (state.profile == null &&
                navigationShell.currentIndex == boardBranchIndex);
        final items = [
          MtNavItem(
            label: l10n.navPlanes,
            icon: Icons.hexagon_outlined,
            activeIcon: Icons.hexagon,
          ),
          MtNavItem(
            label: l10n.navAgenda,
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today,
          ),
          MtNavItem(
            label: l10n.navServices,
            icon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
          ),
          MtNavItem(
            label: l10n.navMe,
            icon: Icons.person_outline,
            activeIcon: Icons.person,
          ),
          if (isBoard)
            MtNavItem(
              label: l10n.navBoard,
              icon: Icons.groups_outlined,
              activeIcon: Icons.groups,
            ),
        ];
        final profile = state.profile;
        final unread = context.watch<NotificationsCubit>().state.unread;
        final current = navigationShell.currentIndex.clamp(0, items.length - 1);
        void openTab(int i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        );
        // Desktop (>= 1024 px): the side rail with the brand, the tabs, the
        // notices and the member at the bottom; no top bar, no bottom bar.
        if (MediaQuery.sizeOf(context).width >= mtRailBreakpoint) {
          return Scaffold(
            body: SafeArea(
              // Tab order: the rail, then the page (DESKTOP.md §9,
              // R4-desktop 11).
              child: FocusTraversalGroup(
                policy: OrderedTraversalPolicy(),
                child: Row(
                  children: [
                    Focus(focusNode: _start, child: const SizedBox.shrink()),
                    FocusTraversalOrder(
                      order: const NumericFocusOrder(1),
                      child: ShellRail(
                        current: current,
                        onTab: openTab,
                        onNotices: () => GoRouter.of(
                          context,
                        ).push(AppRoute.notifications.path),
                      ),
                    ),
                    Expanded(
                      child: FocusTraversalOrder(
                        order: const NumericFocusOrder(2),
                        child: FocusTraversalGroup(
                          child: _BranchSemantics(child: navigationShell),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                ShellTopBar(
                  name: profile?.displayName ?? '',
                  photoUrl: profile?.photoUrl,
                  loading: profile == null && !state.isError,
                  unread: unread,
                  onBell: () =>
                      GoRouter.of(context).push(AppRoute.notifications.path),
                  onAvatar: () => showPhotoSheet(context, profile),
                  // The demo switch is not even wired in a real build.
                  onAvatarLongPress: switch (widget.onAvatarLongPress) {
                    final onLongPress? => () => onLongPress(context),
                    null => null,
                  },
                ),
                Expanded(child: _BranchSemantics(child: navigationShell)),
              ],
            ),
          ),
          resizeToAvoidBottomInset: false,
          bottomNavigationBar: MtNavBar(
            items: items,
            current: current,
            onTap: openTab,
          ),
        );
      },
    );
  }
}

/// The branch navigator in a semantics container of its own. Every page
/// route of that navigator builds a ModalBarrier, which Flutter wraps in
/// BlockSemantics: it drops the semantics of everything painted before it
/// in the same container. The rail (desktop) and the top bar (phone) are
/// painted before the page, so a screen reader could not see them on any
/// tab page (R6-design 1). The container stops the block at the page.
/// It paints nothing.
class _BranchSemantics extends StatelessWidget {
  const _BranchSemantics({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, explicitChildNodes: true, child: child);
}

/// The tab a rail item stands for (the board tab only for the junta).
enum RailTab { planes, agenda, services, me, board, notices }

/// Path of the first page of each tab.
String railTabPath(RailTab t) => switch (t) {
  RailTab.planes => AppRoute.planes.path,
  RailTab.agenda => AppRoute.agenda.path,
  RailTab.services => AppRoute.services.path,
  RailTab.me => AppRoute.me.path,
  RailTab.board => AppRoute.board.path,
  RailTab.notices => AppRoute.notifications.path,
};

/// Label of a tab, for the breadcrumb of a detail page.
String railTabLabel(BuildContext context, RailTab t) {
  final l10n = context.l10n;
  return switch (t) {
    RailTab.planes => l10n.navPlanes,
    RailTab.agenda => l10n.navAgenda,
    RailTab.services => l10n.navServices,
    RailTab.me => l10n.navMe,
    RailTab.board => l10n.navBoard,
    RailTab.notices => l10n.navNotices,
  };
}

/// The desktop rail of the app: the tabs (plus Junta for the board), "Avisos"
/// and the member. The same widget sits beside the tabs and beside every
/// detail page, so the navigation never goes away on a computer (DK1-3).
class ShellRail extends StatefulWidget {
  const ShellRail({
    required this.current,
    required this.onTab,
    required this.onNotices,
    super.key,
  });

  /// Index in the rail: the tabs in order, then "Avisos" last. Use
  /// [ShellRail.indexOf] for a [RailTab].
  final int current;
  final ValueChanged<int> onTab;
  final VoidCallback onNotices;

  @override
  State<ShellRail> createState() => _ShellRailState();

  /// Rail index of [tab] for a member who is ([board]) or is not on the board.
  static int indexOf(RailTab tab, {required bool board}) => switch (tab) {
    RailTab.planes => 0,
    RailTab.agenda => 1,
    RailTab.services => 2,
    RailTab.me => 3,
    RailTab.board => board ? 4 : 0,
    RailTab.notices => board ? 5 : 4,
  };

  /// The tab at rail index [i] (inverse of [indexOf]).
  static RailTab tabAt(int i, {required bool board}) {
    const tabs = [RailTab.planes, RailTab.agenda, RailTab.services, RailTab.me];
    if (i < tabs.length) return tabs[i];
    if (board && i == 4) return RailTab.board;
    return RailTab.notices;
  }
}

class _ShellRailState extends State<ShellRail> {
  @override
  void initState() {
    super.initState();
    // A detail page opened from its address never built the shell: the
    // rail still needs the member (board tab, name) and the unread count.
    final subs = context.read<SubscriptionsCubit>();
    if (subs.state.status.isInitial) subs.load();
    final notices = context.read<NotificationsCubit>();
    if (notices.state.status.isInitial) notices.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<SubscriptionsCubit>().state;
    // As in the bottom bar: on /board with no profile yet, Junta stays lit.
    final isBoard =
        (state.profile?.role.isBoard ?? false) ||
        (state.profile == null && widget.current == boardBranchIndex);
    final profile = state.profile;
    final unread = context.watch<NotificationsCubit>().state.unread;
    final tabs = [
      MtNavItem(
        label: l10n.navPlanes,
        icon: Icons.hexagon_outlined,
        activeIcon: Icons.hexagon,
      ),
      MtNavItem(
        label: l10n.navAgenda,
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
      ),
      MtNavItem(
        label: l10n.navServices,
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
      ),
      MtNavItem(
        label: l10n.navMe,
        icon: Icons.person_outline,
        activeIcon: Icons.person,
      ),
      if (isBoard)
        MtNavItem(
          label: l10n.navBoard,
          icon: Icons.groups_outlined,
          activeIcon: Icons.groups,
        ),
    ];
    return MtSideRail(
      items: [
        ...tabs,
        MtNavItem(
          label: l10n.navNotices,
          icon: Icons.notifications_none,
          activeIcon: Icons.notifications,
          badge: unread > 0,
        ),
      ],
      current: widget.current.clamp(0, tabs.length),
      onTap: (i) => i == tabs.length ? widget.onNotices() : widget.onTab(i),
      member: profile == null
          ? null
          : _RailMember(
              name: profile.displayName,
              number: profile.memberNumber,
              photoUrl: profile.photoUrl,
              onTap: () => showPhotoSheet(context, profile),
            ),
    );
  }
}

/// The member at the bottom of the rail: avatar, name and number. The whole
/// row is one button that opens the photo dialog: reachable with Tab, with
/// the focus ring, the rail items' hover fill and padding (R6-design 2,
/// R6-desktop 1) and a click cursor. It used to be a
/// bare GestureDetector on the avatar, which keyboard focus skipped
/// (R5-desktop 6).
class _RailMember extends StatefulWidget {
  const _RailMember({
    required this.name,
    required this.number,
    required this.photoUrl,
    required this.onTap,
  });

  final String name;
  final int? number;
  final String? photoUrl;
  final VoidCallback onTap;

  @override
  State<_RailMember> createState() => _RailMemberState();
}

class _RailMemberState extends State<_RailMember> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    final number = widget.number;
    final radius = context.mtShape.radius;
    return MtFocusRing(
      radius: radius,
      child: Semantics(
        button: true,
        label: l10n.avatarLabel(widget.name),
        excludeSemantics: true,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (h) => setState(() => _hover = h),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: radius,
          child: Container(
            // The rail items' 12: the avatar sits on the icons' line,
            // inside its fill like they do.
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _hover ? mtRailHoverFill(context) : null,
              borderRadius: radius,
            ),
            child: Row(
              children: [
                MtAvatar(
                  url: widget.photoUrl,
                  semanticLabel: l10n.avatarLabel(widget.name),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      if (number != null)
                        Text(
                          l10n.railMember(number.toString().padLeft(4, '0')),
                          style: TextStyle(
                            fontSize: MtFontSize.sm,
                            color: c.textDim,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
