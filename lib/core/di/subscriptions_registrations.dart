import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_cache.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// The demo scenario store the demo switch sheet uses.
void registerDemoScenarios(GetIt locator) {
  /// Subscriptions Feature ///
  // Demo data when the area is mocked (`MT_DEMO`, no member API, or
  // `MT_MOCKS=subscriptions` in a development build).
  locator
    ..registerLazySingleton<DemoScenarioStore>(
      () => DemoScenarioStore(storage: locator<LocalStorageService>()),
    )
    // The same store, as the domain sees it (the demo switch sheet).
    ..registerLazySingleton<DemoScenarioRepository>(
      locator.get<DemoScenarioStore>,
    );
}

/// Membership and Claude accounts: datasource (member API or demo),
/// repository, use cases and cubits.
void registerSubscriptions(GetIt locator, Set<MockArea> mocks) {
  // Datasources: the real mt-app-api, or the demo scenarios without it.
  locator.registerLazySingleton<SubscriptionsRemoteDataSource>(
    () => !mocks.contains(MockArea.subscriptions)
        ? SubscriptionsRemoteDataSource(
            locator<MtApiClient>(),
            locator<Clock>(),
            features: locator<ServerFeatures>(),
            // Money and seats are never answered from the device.
            readOptions: locator<MtApiCache>().networkOnly,
          )
        : SubscriptionsMockDataSource(
            locator<DemoScenarioStore>(),
            locator<Clock>(),
            // Demo web build address options: `?claude=two`, `?photo=0`.
            claude: DemoClaude.fromName(Uri.base.queryParameters['claude']),
            showPhoto: Uri.base.queryParameters['photo'] != '0',
          ),
  );

  // Repository
  locator.registerLazySingleton<SubscriptionsRepository>(
    () => SubscriptionsRepositoryImpl(
      locator<SubscriptionsRemoteDataSource>(),
      locator<Clock>(),
      // The phone shows its own Google photo (Firebase `photoURL`); the web
      // build uses the server's same-origin copy (S-10), and the demo its
      // own picture.
      devicePhoto:
          mocks.contains(MockArea.subscriptions) || kIsWeb || Environment.webIap
          ? null
          : () => locator<AuthRemoteDataSource>().devicePhoto(),
    ),
  );
  locator.registerFactory(
    () => GetProfileUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetClaudeAccountsUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => QuoteRenewalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => StartRenewalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => OpenBillingPortalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => PreviewCancellationUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => CancelMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => GetJoinUrlUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => ResumeMembershipUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => JoinClaudeWaitlistUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => AddClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => CancelClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => ResumeClaudeAccountUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => OpenClaudeAccountPortalUseCase(locator<SubscriptionsRepository>()),
  );
  locator.registerFactory(
    () => SubscriptionsCubit(
      getProfile: locator<GetProfileUseCase>(),
      getMembership: locator<GetMembershipUseCase>(),
      getClaudeAccounts: locator<GetClaudeAccountsUseCase>(),
      clock: locator<Clock>(),
    ),
  );
  locator.registerFactory(
    () => RenewalCubit(
      locator<QuoteRenewalUseCase>(),
      locator<StartRenewalUseCase>(),
    ),
  );
  locator.registerFactory(
    () => CancellationCubit(
      locator<PreviewCancellationUseCase>(),
      locator<CancelMembershipUseCase>(),
      locator<ResumeMembershipUseCase>(),
    ),
  );
  locator.registerFactory(
    () => ClaudeAccountsCubit(
      add: locator<AddClaudeAccountUseCase>(),
      cancel: locator<CancelClaudeAccountUseCase>(),
      resume: locator<ResumeClaudeAccountUseCase>(),
      portal: locator<OpenClaudeAccountPortalUseCase>(),
      waitlist: locator<JoinClaudeWaitlistUseCase>(),
    ),
  );
  locator.registerFactory(
    () => MembershipActionsCubit(
      billingPortal: locator<OpenBillingPortalUseCase>(),
      joinUrl: locator<GetJoinUrlUseCase>(),
    ),
  );
}
