import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/schedule/domain/repositories/schedule_repository.dart';

/// Clears what the device keeps, then ends the session.
///
/// The schedule cache is optional: the web build behind IAP has no schedule
/// feature (and no Firebase to build it with), so it passes null. Nothing in
/// that cleanup may stop the sign out itself (R2-functional 1).
class SignOutUseCase {
  SignOutUseCase(this._authRepository, [this._scheduleRepository]);

  final AuthRepository _authRepository;
  final ScheduleRepository? _scheduleRepository;

  Future<Result<Unit, Failure>> call() async {
    try {
      await _scheduleRepository?.clearJoinedScheduleLocal();
    } on Object {
      // A cache that cannot be cleared must not keep the member signed in.
    }
    return _authRepository.signOut();
  }
}
