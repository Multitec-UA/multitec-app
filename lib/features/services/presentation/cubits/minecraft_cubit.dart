import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class MinecraftState {
  const MinecraftState({
    this.status = RequestStatus.initial,
    this.server,
    this.busy = false,
    this.lastUpdated,
    this.failure,
  });

  final RequestStatus status;
  final ServiceStatus? server;
  final bool busy;
  final DateTime? lastUpdated;
  final Failure? failure;

  bool get isLoading => server == null && !status.isFailure;
  bool get isError => server == null && status.isFailure;

  MinecraftState copyWith({
    RequestStatus? status,
    ServiceStatus? server,
    bool? busy,
    DateTime? lastUpdated,
    Object? failure = _keep,
  }) => MinecraftState(
    status: status ?? this.status,
    server: server ?? this.server,
    busy: busy ?? this.busy,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
  );
}

const Object _keep = Object();

class MinecraftCubit extends SafeCubit<MinecraftState> {
  MinecraftCubit(this._repo, this._clock) : super(const MinecraftState());

  final ServicesRepository _repo;
  final Clock _clock;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final r = await _repo.getMinecraftStatus();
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

  Future<void> allowMyIp() => _write(_repo.allowMyIp);

  Future<void> remove(String id) => _write(() => _repo.removeAllowedIp(id));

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
