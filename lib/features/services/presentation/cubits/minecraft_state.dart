import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

part 'minecraft_state.freezed.dart';

@freezed
abstract class MinecraftState with _$MinecraftState {
  const factory MinecraftState({
    @Default(RequestStatus.initial) RequestStatus status,
    ServiceStatus? server,

    /// An allow or a remove is being saved.
    @Default(false) bool busy,
    DateTime? lastUpdated,
    Failure? failure,
  }) = _MinecraftState;

  const MinecraftState._();

  bool get isLoading => server == null && !status.isFailure;
  bool get isError => server == null && status.isFailure;
}
