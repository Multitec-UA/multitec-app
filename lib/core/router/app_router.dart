import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/demo_options.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/desktop_detail_frame.dart';
import 'package:multitec_app/core/router/location_hash.dart'
    if (dart.library.js_interop) 'package:multitec_app/core/router/location_hash_web.dart';
import 'package:multitec_app/core/router/router_refresh.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/presentation/screens/announcement_detail_screen.dart';
import 'package:multitec_app/features/auth/domain/enums/authentication_status.dart';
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
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/demo_scenario_sheet.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/visitors_only.dart';

part 'routes/claude_routes.dart';
part 'routes/detail_routes.dart';
part 'routes/legacy_routes.dart';
part 'routes/route_pages.dart';
part 'routes/subscription_routes.dart';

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
/// first thing in `main_web.dart`, only in the web build behind IAP.
void rememberLegacyHashLink() {
  _legacyHash = _hashLocation(locationHash());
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
/// re-runs them on each change; [clock] is the time the screens show;
/// [demo] holds the demo build's address options (off in a real build).
/// Built once, in `bootstrap`.
GoRouter createAppRouter({
  required AuthService authService,
  required Clock clock,
  DemoOptions demo = DemoOptions.off,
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
      builder: (_, _, shell) => ScaffoldWithNestedNavigation(
        navigationShell: shell,
        onAvatarLongPress: demo.enabled ? showDemoScenarioSheet : null,
        simulateOffline: demo.offline,
      ),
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
                        context.push('${AppRoute.notice.path}/${a.id}'),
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
                    // A compile-time constant: a release build without
                    // `MT_CLOUD` drops the Cloud row entirely.
                    showCloud: Environment.cloudEnabled,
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
    ..._subscriptionRoutes(clock, demo),
    ..._claudeRoutes(),
    ..._detailRoutes(clock),
    ..._legacyRoutes(),
  ],
  // Any address the app does not know opens Planes.
  onException: (_, _, router) => router.go(AppRoute.planes.path),
);
