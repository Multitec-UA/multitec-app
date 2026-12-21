import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/demo_options.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/error_reporter.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/firebase_options.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    log('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType}, $error, $stackTrace)');
    super.onError(bloc, error, stackTrace);
  }
}

/// Starts the app: error reporting, Firebase, the service locator, the
/// router (built here with its dependencies) and then [builder]'s widget.
///
/// The demo build's address options (`?offline=1`, `?theme=dark`,
/// `?scenario=`, and `?step=` links) are read here once and passed down as
/// [DemoOptions]; [builder] also gets the demo scenarios, null in a build
/// with the real API.
Future<void> bootstrap(
  FutureOr<Widget> Function(
    GoRouter router,
    DemoOptions demo,
    DemoScenarioRepository? demoScenarios,
  )
  builder,
) async {
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    ErrorReporter().report(
      details.exception,
      stackTrace: details.stack ?? StackTrace.current,
      hint: 'FlutterError',
      fatal: true,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    ErrorReporter().report(
      error,
      stackTrace: stack,
      hint: 'PlatformDispatcher',
      fatal: true,
    );
    return true;
  };

  ErrorWidget.builder = errorBuilderWidget;

  // Bundled fonts carry their licences (read only when someone opens them).
  LicenseRegistry.addLicense(() async* {
    for (final (name, path) in const [
      ('Ubuntu', 'assets/fonts/UFL.txt'),
      ('Martian Mono', 'assets/fonts/OFL-MartianMono.txt'),
      ('Roboto', 'assets/fonts/OFL-Roboto.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(path));
    }
  });

  Bloc.observer = const AppBlocObserver();

  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Behind IAP on the web the member is already signed in: no Firebase.
      if (!Environment.demoMode && !Environment.webIap) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      final demo = DemoOptions.fromQuery(
        Uri.base.queryParameters,
        demoMode: Environment.demoMode,
      );
      await serviceLocatorSetUp();
      DemoScenarioRepository? demoScenarios;
      if (!Environment.hasMtApi) {
        final store = locator<DemoScenarioStore>();
        await store.init();
        // Demo only: `?scenario=expiring` in the address picks the state to
        // show (screenshots, reviews).
        final asked = demo.scenario;
        if (asked != null) store.value = DemoScenario.fromName(asked);
        demoScenarios = locator<DemoScenarioRepository>();
      }
      final authService = locator<AuthService>();
      await authService.initialize();
      final router = createAppRouter(
        authService: authService,
        clock: locator<Clock>(),
        demo: demo,
      );

      runApp(await builder(router, demo, demoScenarios));
    },
    (error, stackTrace) {
      ErrorReporter().report(
        error,
        stackTrace: stackTrace,
        hint: 'ZoneGuarded',
        fatal: true,
      );
    },
  );
}

Widget errorBuilderWidget(FlutterErrorDetails details) {
  final text = kReleaseMode
      ? 'Se ha producido un error'
      : details.exception.toString();

  return Material(
    child: ColoredBox(
      color: Colors.grey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(child: Text(text)),
      ),
    ),
  );
}
