import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/usecases/allow_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/remove_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_state.dart';

/// The Minecraft page: server status and this member's allowed addresses,
/// one write at a time.
class MinecraftCubit extends SafeCubit<MinecraftState> {
  MinecraftCubit({
    required GetMinecraftStatusUseCase getStatus,
    required AllowMinecraftIpUseCase allowIp,
    required RemoveMinecraftIpUseCase removeIp,
    required Clock clock,
  }) : _getStatus = getStatus,
       _allowIp = allowIp,
       _removeIp = removeIp,
       _clock = clock,
       super(const MinecraftState());

  final GetMinecraftStatusUseCase _getStatus;
  final AllowMinecraftIpUseCase _allowIp;
  final RemoveMinecraftIpUseCase _removeIp;
  final Clock _clock;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final r = await _getStatus();
    r.when(
      (s) => emit(
        state.copyWith(
          status: RequestStatus.success,
          server: s,
          lastUpdated: _clock(),
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }

  Future<void> allowMyIp() => _write(_allowIp.call);

  Future<void> remove(String id) => _write(() => _removeIp(id));

  /// The busy step before each result means a repeated, equal result still
  /// reaches the listeners.
  Future<void> _write(
    Future<Result<ServiceStatus, Failure>> Function() action,
  ) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, failure: null));
    final r = await action();
    r.when(
      (s) =>
          emit(state.copyWith(busy: false, server: s, lastUpdated: _clock())),
      (f) => emit(state.copyWith(busy: false, failure: f)),
    );
  }
}
