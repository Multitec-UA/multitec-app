part of '../app_router.dart';

/// Subscription flows: full screen, above the tab bar. [demo] opens the
/// cancellation at a step (`?step=`) in the demo build only.
List<RouteBase> _subscriptionRoutes(Clock clock, DemoOptions demo) => [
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
      final step = demo.stepOf(state.uri);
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
];
