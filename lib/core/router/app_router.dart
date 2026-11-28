import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/router/scaffold_with_nested_navigation.dart';
import 'package:multitec_app/core/ui/screens/not_found_screen.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/presentation/screens/announcement_detail_screen.dart';
import 'package:multitec_app/features/auth/domain/enums/autentication_status.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/agenda_screen.dart';
import 'package:multitec_app/features/events/presentation/screens/event_detail_screen.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/me/presentation/screens/yo_screen.dart';
import 'package:multitec_app/features/me/presentation/widgets/sign_out_flow.dart';
import 'package:multitec_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:multitec_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:multitec_app/features/schedule/domain/entities/schedule_item.dart';
import 'package:multitec_app/features/schedule/domain/entities/schedule_type.dart';
import 'package:multitec_app/features/schedule/presentation/screens/joined_schedules_screen.dart';
import 'package:multitec_app/features/schedule/presentation/screens/schedule_detail_screen.dart';
import 'package:multitec_app/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/screens/minecraft_screen.dart';
import 'package:multitec_app/features/services/presentation/screens/services_screen.dart';
import 'package:multitec_app/features/settings/presentation/screens/help_and_feedback_screen.dart';
import 'package:multitec_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/application_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/fee_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/join_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/payments_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/renew_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_cancel_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_manage_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/seat_request_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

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
  manageSeat: () => context.push(AppRoute.seat.path),
  requestSeat: () => context.push(AppRoute.seatRequest.path),
  waitlist: () => joinWaitlist(context),
);

Clock get _clock => locator<Clock>();

/// Demo only: `?step=2` or `?step=done` in the address opens a flow at that
/// point (screenshots, reviews).
String? _demoStep(GoRouterState state) => state.uri.queryParameters['step'];

GoRoute _page(AppRoute route, Widget Function(BuildContext) build) => GoRoute(
  name: route.name,
  path: route.path,
  parentNavigatorKey: _rootNavigatorKey,
  builder: (context, state) => build(context),
);

final authService = locator<AuthService>();

final goRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoute.login.path,
  refreshListenable: authService.statusListenable,
  redirect: (context, state) {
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
      builder: (context, state) => const SignInScreen(),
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
                child: PlanesScreen(
                  nav: _planesNavigation(context),
                  clock: _clock,
                  onEvent: (id) => context.push('${AppRoute.event.path}/$id'),
                  onAnnouncement: (a) =>
                      context.push(AppRoute.notice.path, extra: a),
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
                  clock: _clock,
                  onOpenEvent: (id) =>
                      context.push('${AppRoute.event.path}/$id'),
                  onOpenOld: () => context.push(AppRoute.schedule.path),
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
                child: ServicesScreen(
                  clock: _clock,
                  onMinecraft: () => context.push(AppRoute.minecraft.path),
                  onClaude: (seat) => context.push(
                    seat == null || seat.state.canRequest
                        ? AppRoute.seatRequest.path
                        : AppRoute.seat.path,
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
                child: YoScreen(
                  clock: _clock,
                  nav: YoNavigation(
                    fee: () => context.push(AppRoute.fee.path),
                    application: () => context.push(AppRoute.application.path),
                    notifications: () =>
                        context.push(AppRoute.notifications.path),
                    help: () =>
                        context.pushNamed(AppRoute.helpAndFeedback.name),
                    leave: () => context.push(AppRoute.feeCancel.path),
                    signOut: () => confirmSignOut(context),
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
                  NoTransitionPage(child: JuntaScreen(clock: _clock)),
            ),
          ],
        ),
      ],
    ),
    // Subscription flows: full screen, above the tab bar.
    _page(
      AppRoute.fee,
      (context) => FeeManageScreen(
        clock: _clock,
        onCancel: () => context.push(AppRoute.feeCancel.path),
        onRenew: () => context.push(AppRoute.feeRenew.path),
        onJoin: () => context.push(AppRoute.join.path),
      ),
    ),
    _page(
      AppRoute.feeRenew,
      (context) => BlocProvider(
        create: (_) => locator<RenewalCubit>()..loadQuote(),
        child: RenewScreen(clock: _clock),
      ),
    ),
    _page(AppRoute.feePayments, (context) => const PaymentsScreen()),
    GoRoute(
      name: AppRoute.feeCancel.name,
      path: AppRoute.feeCancel.path,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final step = Environment.demoMode ? _demoStep(state) : null;
        return BlocProvider(
          create: (_) => locator<CancellationCubit>()..loadPreview(),
          child: CancelFeeScreen(
            onDone: () => context.go(AppRoute.planes.path),
            initialStep: step == '2' || step == 'done' ? 1 : 0,
            autoConfirm: step == 'done',
          ),
        );
      },
    ),
    _page(AppRoute.join, (context) => const JoinScreen()),
    _page(AppRoute.application, (context) => const ApplicationScreen()),
    _page(
      AppRoute.seat,
      (context) => BlocProvider(
        create: (_) => locator<ClaudeSeatCubit>()..load(),
        child: SeatManageScreen(
          clock: _clock,
          onCancel: () => context.push(AppRoute.seatCancel.path),
          onRequest: () => context.push(AppRoute.seatRequest.path),
        ),
      ),
    ),
    _page(
      AppRoute.seatRequest,
      (context) => BlocProvider(
        create: (_) => locator<ClaudeSeatCubit>()..load(),
        child: SeatRequestScreen(clock: _clock),
      ),
    ),
    GoRoute(
      name: AppRoute.seatCancel.name,
      path: AppRoute.seatCancel.path,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final step = Environment.demoMode ? _demoStep(state) : null;
        return BlocProvider(
          create: (_) => locator<ClaudeSeatCubit>()..load(),
          child: SeatCancelScreen(
            clock: _clock,
            onDone: () => context.go(AppRoute.planes.path),
            initialStep: step == '2' || step == 'done' ? 1 : 0,
            autoConfirm: step == 'done',
          ),
        );
      },
    ),
    _page(
      AppRoute.minecraft,
      (context) => BlocProvider(
        create: (_) => locator<MinecraftCubit>()..load(),
        child: MinecraftScreen(clock: _clock),
      ),
    ),
    _page(
      AppRoute.notifications,
      (context) => NotificationsScreen(clock: _clock),
    ),
    GoRoute(
      name: AppRoute.event.name,
      path: '${AppRoute.event.path}/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          EventDetailScreen(eventId: state.pathParameters['id']!),
    ),
    GoRoute(
      name: AppRoute.notice.name,
      path: AppRoute.notice.path,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final a = state.extra as Announcement?;
        return a == null
            ? const NotFoundScreen()
            : AnnouncementDetailScreen(announcement: a);
      },
    ),
    // The earlier schedule and profile features, kept reachable.
    GoRoute(
      name: AppRoute.schedule.name,
      path: AppRoute.schedule.path,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ScheduleScreen(initialTab: state.extra as ScheduleType?),
      routes: [
        GoRoute(
          path: AppRoute.scheduleDetail.path.substring(1),
          name: AppRoute.scheduleDetail.name,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) {
            final item = state.extra as ScheduleItem?;
            if (item != null) return ScheduleDetailScreen(item: item);
            return const NotFoundScreen();
          },
        ),
      ],
    ),
    GoRoute(
      name: AppRoute.profile.name,
      path: AppRoute.profile.path,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProfileScreen(),
      routes: [
        GoRoute(
          path: AppRoute.joinedSchedules.path.substring(1),
          name: AppRoute.joinedSchedules.name,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const JoinedSchedulesScreen(),
        ),
        GoRoute(
          path: AppRoute.settings.path.substring(1),
          name: AppRoute.settings.name,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: AppRoute.helpAndFeedback.path.substring(1),
              name: AppRoute.helpAndFeedback.name,
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const HelpAndFeedbackScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => const NotFoundScreen(),
);
