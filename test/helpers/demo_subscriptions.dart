import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';

/// The app's subscriptions repository on the demo data source, with the
/// demo's knobs at hand for tests.
class DemoSubscriptionsRepo extends SubscriptionsRepositoryImpl {
  DemoSubscriptionsRepo(DemoScenarioStore store, Clock clock)
    : this._(SubscriptionsMockDataSource(store, clock), clock);

  DemoSubscriptionsRepo._(this.dataSource, Clock clock)
    : super(dataSource, clock);

  final SubscriptionsMockDataSource dataSource;

  DemoClaudeAccounts get claudeDemo => dataSource.claudeDemo;

  CancelReason? get lastCancelReason => dataSource.lastCancelReason;

  void dispose() => dataSource.dispose();
}

/// The app's subscriptions repository over [api], as wired for the real
/// mt-app-api.
SubscriptionsRepositoryImpl httpSubscriptionsRepository(
  NetworkService api,
  Clock clock, {
  ServerFeatures? features,
  String? Function()? devicePhoto,
}) => SubscriptionsRepositoryImpl(
  SubscriptionsRemoteDataSource(api, clock, features: features),
  clock,
  devicePhoto: devicePhoto,
);
