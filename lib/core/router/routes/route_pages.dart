part of '../app_router.dart';

PlanesNavigation _planesNavigation(BuildContext context) => PlanesNavigation(
  manageFee: () => context.push(AppRoute.fee.path),
  payments: () => context.push(AppRoute.feePayments.path),
  renew: () => context.push(AppRoute.feeRenew.path),
  join: () => context.push(AppRoute.join.path),
  application: () => context.push(AppRoute.application.path),
);

/// Where the Claude band's buttons lead (S-6). No "Únete" here: Planes and
/// Servicios show the fee next to the band; /seat and /seat/request add it.
/// [context] must sit under [_claudeActions].
ClaudeNav _claudeNav(BuildContext context) => ClaudeNav(
  manage: () => context.push(AppRoute.seat.path),
  choose: () => context.push(AppRoute.seatRequest.path),
  add: () => context.push(AppRoute.seatRequest.path),
  // Card and receipts of one Claude account: its own Stripe portal.
  portal: (id) => context.read<ClaudeAccountsCubit>().openPortal(id),
  waitlist: () => context.read<ClaudeAccountsCubit>().joinWaitlist(),
);

/// The Claude accounts' actions for the page [build] makes, with what each
/// result does on screen (the page to open, the snackbar).
Widget _claudeActions(WidgetBuilder build) => BlocProvider(
  create: (_) => locator<ClaudeAccountsCubit>(),
  child: ClaudeAccountsEffects(child: Builder(builder: build)),
);

/// The fee's Stripe pages (billing portal, a visitor's checkout) for
/// [child], opened when they arrive.
Widget _membershipActions(Widget child) => BlocProvider(
  create: (_) => locator<MembershipActionsCubit>(),
  child: MembershipActionsEffects(child: child),
);

/// Demo only: `?step=2` or `?step=done` in the address opens a flow at that
/// point (screenshots, reviews).
String? _demoStep(GoRouterState state) => state.uri.queryParameters['step'];

/// A detail page over the tabs. On a phone it covers the screen as always;
/// on a desktop the rail stays beside it with [tab] lit (DK1-3).
GoRoute _page(
  AppRoute route,
  Widget Function(BuildContext) build, {
  RailTab tab = RailTab.planes,
  List<(String Function(BuildContext), String)> between = const [],
}) => GoRoute(
  name: route.name,
  path: route.path,
  parentNavigatorKey: _rootNavigatorKey,
  pageBuilder: (context, state) => _detail(
    state,
    tab: tab,
    between: between,
    child: Builder(builder: build),
  ),
);

/// The page of a detail route: [MtDetailPage] (go_router's own
/// `MaterialPage` on a phone) holding the [DesktopDetailFrame].
Page<void> _detail(
  GoRouterState state, {
  required RailTab tab,
  required Widget child,
  List<(String Function(BuildContext), String)> between = const [],
}) => MtDetailPage<void>(
  key: state.pageKey,
  name: state.name ?? state.path,
  restorationId: state.pageKey.value,
  child: DesktopDetailFrame(tab: tab, between: between, child: child),
);

/// "Mi cuota" as the step between Planes and the fee's own pages.
final List<(String Function(BuildContext), String)> _underFee = [
  ((c) => c.l10n.feeManageTitle, AppRoute.fee.path),
];
