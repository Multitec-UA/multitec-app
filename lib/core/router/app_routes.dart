/// Route identity (names and paths) for the app.
///
/// Kept free of any screen or router imports so feature code can reference
/// routes type-safely (e.g. `AppRoute.fee.path`) without creating a circular
/// dependency on `app_router.dart`, which imports every screen.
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
