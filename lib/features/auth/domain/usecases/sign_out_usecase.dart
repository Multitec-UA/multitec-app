import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';

/// Clears what the device keeps, then ends the session.
///
/// The device data is optional: the web build behind IAP keeps nothing on the
/// device, so it passes null. Nothing in that cleanup may stop the sign out
/// itself (R2-functional 1).
class SignOutUseCase {
  SignOutUseCase(this._authRepository, [this._deviceData]);

  final AuthRepository _authRepository;
  final DeviceDataRepository? _deviceData;

  Future<Result<Unit, Failure>> call() async {
    // Data that cannot be cleared must not keep the member signed in, so the
    // cleanup's result is not waited on to decide anything.
    await _deviceData?.clear();
    return _authRepository.signOut();
  }
}
