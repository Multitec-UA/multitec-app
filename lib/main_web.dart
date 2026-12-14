import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/bootstrap.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/features/app/presentation/app.dart';

/// The web build at app.multitecua.com, behind Google IAP. Build with
/// `flutter build web --release -t lib/main_web.dart --dart-define=MT_WEB_IAP=true`
/// (the root Dockerfile does): same-origin `/api`, no Firebase, no sign-in
/// screen, sign out through IAP.
///
/// Addresses are plain paths (`/fee`, `/seat/cancel`): the server answers
/// every path without a dot with `index.html`. Old `/#/fee` links still work
/// (the router reads the hash once).
void main() {
  if (Environment.webIap) rememberLegacyHashLink();
  usePathUrlStrategy();
  // `context.push` changes the address too, so a reload stays on the screen
  // the member is reading (R2-functional 9).
  GoRouter.optionURLReflectsImperativeAPIs = true;
  bootstrap(
    (router, demo, demoScenarios) =>
        App(router: router, demo: demo, demoScenarios: demoScenarios),
  );
}
