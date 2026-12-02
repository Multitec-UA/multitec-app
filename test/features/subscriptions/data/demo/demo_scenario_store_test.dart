import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';

void main() {
  final now = DateTime(2026, 11, 28, 10);

  test('the store is the domain port of the demo scenario', () async {
    final DemoScenarioRepository port = DemoScenarioStore();
    expect(port.scenario, DemoScenario.active);
    await port.select(DemoScenario.junta);
    expect(port.scenario, DemoScenario.junta);
  });

  test('simulateOffline: reads fail once the first load is done', () async {
    final store = DemoScenarioStore();
    final repo = DemoSubscriptionsRepository(store, () => now);
    addTearDown(repo.dispose);

    expect(store.isOffline, isFalse);
    store.simulateOffline();
    expect(store.isOffline, isTrue);

    // The first load still works, so the screens have something to show.
    expect((await repo.getMembership()).isSuccess(), isTrue);
    final second = await repo.getProfile();
    expect(second.tryGetError(), isA<NetworkFailure>());
  });

  test('without simulateOffline the demo never fails', () async {
    final store = DemoScenarioStore();
    final repo = DemoSubscriptionsRepository(store, () => now);
    addTearDown(repo.dispose);

    await repo.getMembership();
    expect((await repo.getProfile()).isSuccess(), isTrue);
  });
}
