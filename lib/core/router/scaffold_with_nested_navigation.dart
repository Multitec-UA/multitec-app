import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/me/presentation/widgets/photo_sheet.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/shell/presentation/widgets/shell_top_bar.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/demo_scenario_sheet.dart';

/// Branch index of the board tab; it only exists for the role junta.
const int boardBranchIndex = 4;

/// Tabs: Planes, Agenda, Servicios, Yo, plus Junta for the board.
class ScaffoldWithNestedNavigation extends StatefulWidget {
  const ScaffoldWithNestedNavigation({required this.navigationShell, Key? key})
    : super(key: key ?? const ValueKey('ScaffoldWithNestedNavigation'));

  final StatefulNavigationShell navigationShell;

  @override
  State<ScaffoldWithNestedNavigation> createState() =>
      _ScaffoldWithNestedNavigationState();
}

class _ScaffoldWithNestedNavigationState
    extends State<ScaffoldWithNestedNavigation> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    // The role decides the tabs, so the profile loads with the shell.
    final cubit = context.read<SubscriptionsCubit>();
    if (cubit.state.status.isInitial) {
      cubit.load().then((_) {
        // Demo only (`?offline=1`): the next refresh fails, to show the
        // offline state.
        if (Environment.demoMode &&
            Uri.base.queryParameters['offline'] == '1' &&
            locator.isRegistered<DemoScenarioStore>()) {
          locator<DemoScenarioStore>().offline = true;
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
        final isBoard = state.profile?.role.isBoard ?? false;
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
          final railItems = [
            ...items,
            MtNavItem(
              label: l10n.navNotices,
              icon: Icons.notifications_none,
              activeIcon: Icons.notifications,
              badge: unread > 0,
            ),
          ];
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  MtSideRail(
                    items: railItems,
                    current: current,
                    onTap: (i) => i == items.length
                        ? GoRouter.of(context).push(AppRoute.notifications.path)
                        : openTab(i),
                    member: profile == null
                        ? null
                        : _RailMember(
                            name: profile.displayName,
                            number: profile.memberNumber,
                            photoUrl: profile.photoUrl,
                            onTap: () => showPhotoSheet(context, profile),
                          ),
                  ),
                  Expanded(child: navigationShell),
                ],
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
                  onAvatarLongPress: Environment.demoMode
                      ? () => showDemoScenarioSheet(context)
                      : null,
                ),
                Expanded(child: navigationShell),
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

/// The member at the bottom of the rail: avatar, name and number.
class _RailMember extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Row(
      children: [
        MtAvatar(
          url: photoUrl,
          semanticLabel: l10n.avatarLabel(name),
          onTap: onTap,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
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
                  style: TextStyle(fontSize: MtFontSize.sm, color: c.textDim),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
