import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';

export 'package:multitec_app/features/subscriptions/domain/entities/demo_scenario.dart';

/// Current demo scenario; listenable so the demo repositories reset their
/// session state when it changes.
class DemoScenarioStore extends ValueNotifier<DemoScenario>
    implements DemoScenarioRepository {
  DemoScenarioStore({
    DemoScenario initial = DemoScenario.active,
    LocalStorageService? storage,
  }) : _storage = storage,
       super(initial);

  final LocalStorageService? _storage;

  bool _offline = false;

  /// Whether reads fail after the first load (see [simulateOffline]).
  bool get isOffline => _offline;

  @override
  DemoScenario get scenario => value;

  @override
  void simulateOffline() => _offline = true;

  Future<void> init() async {
    final saved = await _storage?.getData(LocalStorageKeys.demoScenario);
    if (saved != null) value = DemoScenario.fromName(saved);
  }

  @override
  Future<void> select(DemoScenario scenario) async {
    value = scenario;
    await _storage?.saveData(LocalStorageKeys.demoScenario, scenario.name);
  }
}
