import 'package:flutter/foundation.dart' show kReleaseMode, visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/di/auth_registrations.dart';
import 'package:multitec_app/core/di/content_registrations.dart';
import 'package:multitec_app/core/di/core_registrations.dart';
import 'package:multitec_app/core/di/settings_registrations.dart';
import 'package:multitec_app/core/di/subscriptions_registrations.dart';

export 'auth_registrations.dart' show buildSignOutUseCase;
export 'content_registrations.dart' show registerContentDataSources;
export 'core_registrations.dart' show apiLanguageCode;

final locator = GetIt.instance;

/// The areas this build backs with demo data (see [resolveMockAreas]).
/// Release builds never honour `MT_MOCKS`, so a partial mock can never ship.
@visibleForTesting
Set<MockArea> buildMockAreas({
  bool release = kReleaseMode,
  bool webIap = Environment.webIap,
  bool demo = Environment.demoMode,
  bool? hasApi,
  String requested = requestedMockAreas,
}) => resolveMockAreas(
  release: release,
  webIap: webIap,
  demo: demo,
  hasApi: hasApi ?? Environment.hasMtApi,
  requested: requested,
);

/// Registers every area, each from its own file in this folder, in this
/// order.
Future<void> serviceLocatorSetUp() async {
  // Chosen once: which areas run on demo data in this build.
  final mocks = buildMockAreas();

  registerStorage(locator);
  registerSettings(locator);
  registerAuth(locator, mocks);
  registerClock(locator);
  registerDemoScenarios(locator);
  registerMemberApi(locator);
  registerSubscriptions(locator, mocks);
  registerContent(locator, mocks);
  registerSettingsUseCases(locator);

  await locator.allReady();
}
