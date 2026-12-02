import 'package:multitec_app/features/subscriptions/domain/entities/demo_scenario.dart';

/// Demo build only: the scenario the demo data shows, and its switches.
abstract interface class DemoScenarioRepository {
  /// The scenario shown now.
  DemoScenario get scenario;

  /// Shows [scenario] from now on and remembers it on this device.
  Future<void> select(DemoScenario scenario);

  /// From now on every read after the first load fails, to show the offline
  /// state (`?offline=1`).
  void simulateOffline();
}
