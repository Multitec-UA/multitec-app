part of '../app_router.dart';

/// The first app's screens: their paths redirect to the v2 tabs.
List<RouteBase> _legacyRoutes() => [
  GoRoute(
    name: AppRoute.schedule.name,
    path: AppRoute.schedule.path,
    redirect: (_, _) => AppRoute.agenda.path,
    routes: [
      GoRoute(
        name: AppRoute.scheduleDetail.name,
        path: AppRoute.scheduleDetail.path.substring(1),
        redirect: (_, _) => AppRoute.agenda.path,
      ),
    ],
  ),
  GoRoute(
    name: AppRoute.profile.name,
    path: AppRoute.profile.path,
    redirect: (_, _) => AppRoute.me.path,
    routes: [
      GoRoute(
        name: AppRoute.joinedSchedules.name,
        path: AppRoute.joinedSchedules.path.substring(1),
        redirect: (_, _) => AppRoute.agenda.path,
      ),
      GoRoute(
        name: AppRoute.settings.name,
        path: AppRoute.settings.path.substring(1),
        redirect: (_, _) => AppRoute.me.path,
        routes: [
          GoRoute(
            name: AppRoute.helpAndFeedback.name,
            path: AppRoute.helpAndFeedback.path.substring(1),
            redirect: (_, _) => AppRoute.me.path,
          ),
        ],
      ),
    ],
  ),
  // The same pages typed without their old `/profile` parent.
  for (final (from, to) in const [
    ('/joinedschedules', '/agenda'),
    ('/settings', '/me'),
    ('/help-feedback', '/me'),
  ])
    GoRoute(path: from, redirect: (_, _) => to),
];
