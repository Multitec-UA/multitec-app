part of '../app_router.dart';

/// The Claude accounts' pages, over the tabs.
List<RouteBase> _claudeRoutes() => [
  _page(
    AppRoute.seat,
    (context) => _claudeActions(
      (_) => ClaudeManageScreen(
        onAdd: () => context.push(AppRoute.seatRequest.path),
        onChoose: () => context.push(AppRoute.seatRequest.path),
        onJoin: () => context.push(AppRoute.join.path),
      ),
    ),
  ),
  _page(
    AppRoute.seatRequest,
    (context) => _claudeActions(
      (_) => ClaudeChooseScreen(onJoin: () => context.push(AppRoute.join.path)),
    ),
    between: [((c) => 'Claude', AppRoute.seat.path)],
  ),
  // The old single-seat cancel flow: each account now cancels on its own
  // card in the manage screen.
  GoRoute(
    name: AppRoute.seatCancel.name,
    path: AppRoute.seatCancel.path,
    redirect: (_, _) => AppRoute.seat.path,
  ),
];
