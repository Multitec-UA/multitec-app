part of '../app_router.dart';

/// Detail pages of the other tabs: Minecraft, notifications, an event, a
/// notice.
List<RouteBase> _detailRoutes(Clock clock) => [
  _page(
    AppRoute.minecraft,
    (context) => BlocProvider(
      create: (_) => locator<MinecraftCubit>()..load(),
      child: MinecraftScreen(
        clock: clock,
        onJoin: () => context.push(AppRoute.join.path),
      ),
    ),
    tab: RailTab.services,
  ),
  _page(
    AppRoute.notifications,
    (context) => NotificationsScreen(clock: clock),
    tab: RailTab.notices,
  ),
  GoRoute(
    name: AppRoute.event.name,
    path: '${AppRoute.event.path}/:id',
    parentNavigatorKey: _rootNavigatorKey,
    pageBuilder: (context, state) => _detail(
      state,
      tab: RailTab.agenda,
      child: EventDetailScreen(eventId: state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    name: AppRoute.notice.name,
    path: AppRoute.notice.path,
    parentNavigatorKey: _rootNavigatorKey,
    pageBuilder: (context, state) {
      final a = state.extra as Announcement?;
      return _detail(
        state,
        tab: RailTab.notices,
        child: a == null
            ? const NotFoundScreen()
            : AnnouncementDetailScreen(announcement: a),
      );
    },
  ),
];
