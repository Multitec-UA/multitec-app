import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_cache.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
import 'package:multitec_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:multitec_app/features/auth/data/repositories/device_data_repository_impl.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';

/// The sign out of this build. The IAP web build keeps nothing on the device
/// and has no local database to open before IAP's sign-out page
/// (R2-functional 1), so it clears nothing.
@visibleForTesting
SignOutUseCase buildSignOutUseCase(
  GetIt l, {
  bool webIap = Environment.webIap,
}) => SignOutUseCase(
  l<AuthRepository>(),
  webIap ? null : l<DeviceDataRepository>(),
);

/// Sign-in: datasource for this build, repository, session service, use
/// cases and cubit, and the device data a sign-out clears.
void registerAuth(GetIt locator, Set<MockArea> mocks) {
  /// Auth Feature ///
  // Datasources
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => Environment.webIap
        ? IapAuthDataSource(
            signOutUrl: Uri.base.resolve(Environment.iapSignOutPath),
          )
        : mocks.contains(MockArea.auth)
        ? AuthMockDataSource()
        : AuthRemoteDataSource(),
  );

  // Repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(locator<AuthRemoteDataSource>()),
  );

  // Services
  locator.registerLazySingleton<AuthService>(
    () => AuthService(
      locator<AuthRepository>(),
      // No answer kept for one member may be served to the next one, whoever
      // ends the session. The IAP web build keeps nothing on the device.
      deviceData: Environment.webIap ? null : locator<DeviceDataRepository>(),
    ),
  );

  // UseCases
  locator.registerFactory(
    () => SignInWithGoogleUseCase(locator<AuthRepository>()),
  );
  locator.registerFactory(() => buildSignOutUseCase(locator));

  // Cubits
  locator.registerFactory(
    () => SignInCubit(locator<SignInWithGoogleUseCase>()),
  );

  /// Device data ///
  locator.registerLazySingleton<DeviceDataRepository>(
    () => DeviceDataRepositoryImpl(
      locator<LocalDatabase>(),
      // Waits for the cache when the session ends before it is ready.
      clearApiCache: () async => (await locator.getAsync<MtApiCache>()).clear(),
    ),
  );
}
