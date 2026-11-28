import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';

/// Which person the demo data pretends to be, so every state of the
/// subscription screens can be shown.
enum DemoScenario {
  active,
  expiring,
  expired,
  pendingApproval,
  noAutoRenew,
  feePaymentFailed,
  seatPaymentFailed,
  programmeFull,
  applicationRejected,
  applicationRefunded,
  notMember,
  junta;

  static DemoScenario fromName(String? name) => DemoScenario.values.firstWhere(
    (s) => s.name == name,
    orElse: () => DemoScenario.active,
  );
}

/// Current demo scenario; listenable so the demo repositories and a debug
/// switch stay in sync.
class DemoScenarioStore extends ValueNotifier<DemoScenario> {
  DemoScenarioStore({
    DemoScenario initial = DemoScenario.active,
    LocalStorageService? storage,
  }) : _storage = storage,
       super(initial);

  final LocalStorageService? _storage;

  /// Demo only: after the first load every read fails, to show the offline
  /// state (`?offline=1`).
  bool offline = false;

  Future<void> init() async {
    final saved = await _storage?.getData(LocalStorageKeys.demoScenario);
    if (saved != null) value = DemoScenario.fromName(saved);
  }

  Future<void> select(DemoScenario scenario) async {
    value = scenario;
    await _storage?.saveData(LocalStorageKeys.demoScenario, scenario.name);
  }
}
