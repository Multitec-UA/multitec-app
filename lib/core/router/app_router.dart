import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/desktop_detail_frame.dart';
import 'package:multitec_app/core/router/location_hash.dart'
    if (dart.library.js_interop) 'package:multitec_app/core/router/location_hash_web.dart';
import 'package:multitec_app/core/router/router_refresh.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/ui/screens/not_found_screen.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/presentation/screens/announcement_detail_screen.dart';
import 'package:multitec_app/features/auth/domain/enums/autentication_status.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';
import 'package:multitec_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/me/presentation/widgets/help_sheet.dart';
import 'package:multitec_app/features/me/presentation/widgets/sign_out_flow.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/application_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_choose_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/claude_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/fee_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/join_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/payments_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/visitors_only.dart';

enum AppRoute {
  login('/login'),
  home('/home'),
  planes('/planes'),
  agenda('/agenda'),
  services('/services'),
  me('/me'),
  board('/board'),
  fee('/fee'),
  feeRenew('/fee/renew'),
  feePayments('/fee/payments'),
  feeCancel('/fee/cancel'),
  join('/join'),
  application('/application'),
  event('/event'),
  notice('/notice'),
  minecraft('/minecraft'),
  notifications('/notifications'),
  seat('/seat'),
  seatRequest('/seat/request'),
  seatCancel('/seat/cancel'),

  // Screens of the first app, gone in v2. The paths stay as redirects so old
  // links and bookmarks still land somewhere useful.
  schedule('/schedule'),
  scheduleDetail('/detail'),
  joinedSchedules('/joinedschedules'),
  profile('/profile'),
  settings('/settings'),
  helpAndFeedback('/help-feedback');

  const AppRoute(this.path);
  final String path;
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellKeys = List.generate(
  5,
  (i) => GlobalKey<NavigatorState>(debugLabel: 'shell tab $i'),
);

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

/// Short paths people type or bookmark, and where they go.
const Map<String, String> _aliases = {
  '/': '/planes',
  '/fee/manage': '/fee',
  '/seat/manage': '/seat',
  '/claude': '/seat',
  '/home': '/planes',
};

/// The web app used `/#/fee` addresses before it moved to path addresses
/// (`/fee`). A hash link from then is read once, on the first navigation.
String? _legacyHash;

/// Reads an old `/#/fee` link before Flutter rewrites the address. Called
/// first thing in `main_web.dart`.
void rememberLegacyHashLink() {
  if (Environment.webIap) _legacyHash = _hashLocation(locationHash());
}

String? _hashLocation(String hash) {
  final f = hash.startsWith('#') ? hash.substring(1) : hash;
  if (!f.startsWith('/') || f == '/') return null;
  return f;
}

/// Where [uri] really points: a legacy hash link, an alias, or a path with
/// a trailing slash. Null when it is fine as it is.
@visibleForTesting
String? normalizeLocation(Uri uri, {String? legacyHash}) {
  final path = uri.path.isEmpty ? '/' : uri.path;
  if (path == '/' && legacyHash != null) return legacyHash;
  final alias = _aliases[path];
  if (alias != null) return alias;
  if (path.length > 1 && path.endsWith('/')) {
    return path.substring(0, path.length - 1);
  }
  return null;
}

/// The app's router. [authService] decides the sign-in redirects and
/// re-runs them on each change; [clock] is the time the screens show.
/// Built once, in `bootstrap`.
GoRouter createAppRouter({
  required AuthService authService,
  required Clock clock,
}) => GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoute.login.path,
  refreshListenable: RouterRefresh(authService.statusChanges),
  redirect: (context, state) {
    if (authService.status == AuthenticationStatus.authenticated) {
      final legacy = _legacyHash;
      _legacyHash = null;
      // The old hash link wins over the start pages (`/`, sign-in, home).
      final start = state.uri.path;
      if (legacy != null &&
          (start == '/' ||
              start.isEmpty ||
              start == AppRoute.login.path ||
              start == AppRoute.home.path)) {
        return legacy;
      }
      final normal = normalizeLocation(state.uri);
      if (normal != null) return normal;
    }
    final path = state.matchedLocation;
    switch (authService.status) {
      case AuthenticationStatus.unauthenticated:
        return path == AppRoute.login.path ? null : AppRoute.login.path;

      case AuthenticationStatus.authenticated:
        if (path == AppRoute.login.path || path == AppRoute.home.path) {
          return AppRoute.planes.path;
        }
        return null;

      case AuthenticationStatus.unknown:
        return AppRoute.login.path;
    }
  },
  routes: [
    GoRoute(
      name: AppRoute.login.name,
      path: AppRoute.login.path,
      builder: (context, state) => BlocProvider(
        create: (_) => locator<SignInCubit>(),
        child: const SignInScreen(),
      ),
    ),
    GoRoute(
      name: AppRoute.home.name,
      path: AppRoute.home.path,
      redirect: (_, _) => AppRoute.planes.path,
    ),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) =>
          ScaffoldWithNestedNavigation(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellKeys[0],
          routes: [
            GoRoute(
              name: AppRoute.planes.name,
              path: AppRoute.planes.path,
              pageBuilder: (context, state) => NoTransitionPage(
                child: _claudeActions(
                  (context) => PlanesScreen(
                    nav: _planesNavigation(context),
                    // The band's buttons on the home tab lead to the same
                    // places as in Servicios (R4-functional 1).
                    claudeNav: _claudeNav(context),
                    clock: clock,
                    onEvent: (id) => context.push('${AppRoute.event.path}/$id'),
                    onAnnouncement: (a) =>
                        context.push(AppRoute.notice.path, extra: a),
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeys[1],
          routes: [
            GoRoute(
              name: AppRoute.agenda.name,
              path: AppRoute.agenda.path,
              pageBuilder: (context, state) => NoTransitionPage(
                child: AgendaScreen(
                  clock: clock,
                  onOpenEvent: (id) =>
                      context.push('${AppRoute.event.path}/$id'),
                  // Desktop: the event in the detail pane is in the address.
                  selectedId: state.uri.queryParameters['e'],
                  onSelect: (id) => context.go('${AppRoute.agenda.path}?e=$id'),
                  // A correction of the address replaces the history entry,
                  // so it adds no Back step (R5-functional 1).
                  onRedirect: (id) => Router.neglect(
                    context,
                    () => context.go('${AppRoute.agenda.path}?e=$id'),
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeys[2],
          routes: [
            GoRoute(
              name: AppRoute.services.name,
              path: AppRoute.services.path,
              pageBuilder: (context, state) => NoTransitionPage(
                child: _claudeActions(
                  (context) => ServicesScreen(
                    clock: clock,
                    claudeNav: _claudeNav(context),
                    onFee: () => context.push(AppRoute.fee.path),
                    onMinecraft: () => context.push(AppRoute.minecraft.path),
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeys[3],
          routes: [
            GoRoute(
              name: AppRoute.me.name,
              path: AppRoute.me.path,
              pageBuilder: (context, state) => NoTransitionPage(
                child: RepositoryProvider<SignOutUseCase>(
                  create: (_) => locator<SignOutUseCase>(),
                  child: Builder(
                    builder: (context) => YoScreen(
                      clock: clock,
                      nav: YoNavigation(
                        fee: () => context.push(AppRoute.fee.path),
                        application: () =>
                            context.push(AppRoute.application.path),
                        notifications: () =>
                            context.push(AppRoute.notifications.path),
                        help: () => showHelpSheet(context),
                        leave: () => context.push(AppRoute.feeCancel.path),
                        signOut: () => confirmSignOut(
                          context,
                          context.read<SignOutUseCase>(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeys[4],
          routes: [
            GoRoute(
              name: AppRoute.board.name,
              path: AppRoute.board.path,
              pageBuilder: (context, state) =>
                  NoTransitionPage(child: JuntaScreen(clock: clock)),
            ),
          ],
        ),
      ],
    ),
    // Subscription flows: full screen, above the tab bar.
    _page(
      AppRoute.fee,
      (context) => _membershipActions(
        FeeManageScreen(
          clock: clock,
          onCancel: () => context.push(AppRoute.feeCancel.path),
          onRenew: () => context.push(AppRoute.feeRenew.path),
          onJoin: () => context.push(AppRoute.join.path),
        ),
      ),
    ),
    _page(
      AppRoute.feeRenew,
      (context) => BlocProvider(
        create: (_) => locator<RenewalCubit>()..loadQuote(),
        child: RenewScreen(clock: clock),
      ),
      between: _underFee,
    ),
    _page(
      AppRoute.feePayments,
      (context) => _membershipActions(const PaymentsScreen()),
      between: _underFee,
    ),
    GoRoute(
      name: AppRoute.feeCancel.name,
      path: AppRoute.feeCancel.path,
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final step = Environment.demoMode ? _demoStep(state) : null;
        return _detail(
          state,
          tab: RailTab.planes,
          between: _underFee,
          child: BlocProvider(
            create: (_) => locator<CancellationCubit>()..loadPreview(),
            child: CancelFeeScreen(
              onDone: () => context.go(AppRoute.planes.path),
              initialStep: step == '2' || step == 'done' ? 1 : 0,
              autoConfirm: step == 'done',
            ),
          ),
        );
      },
    ),
    // Visitor pages: a member is sent to the fee screen (R2-11).
    _page(
      AppRoute.join,
      (context) => VisitorsOnly(
        onMember: () => context.pushReplacement(AppRoute.fee.path),
        child: _membershipActions(const JoinScreen()),
      ),
    ),
    _page(
      AppRoute.application,
      (context) => VisitorsOnly(
        onMember: () => context.pushReplacement(AppRoute.fee.path),
        keepWithApplication: true,
        child: const ApplicationScreen(),
      ),
    ),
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
        (_) =>
            ClaudeChooseScreen(onJoin: () => context.push(AppRoute.join.path)),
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
    // The first app's screens: their paths redirect to the v2 tabs.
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
  ],
  // Any address the app does not know opens Planes.
  onException: (_, _, router) => router.go(AppRoute.planes.path),
);
