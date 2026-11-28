import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';

class CancellationCubit extends SafeCubit<CancellationState> {
  CancellationCubit(this._preview, this._cancel)
    : super(const CancellationState());

  final PreviewCancellationUseCase _preview;
  final CancelMembershipUseCase _cancel;

  /// What is kept and what is lost, shown before the member confirms.
  Future<void> loadPreview() async {
    emit(
      state.copyWith(phase: CancellationPhase.loadingPreview, failure: null),
    );
    final result = await _preview();
    result.when(
      (p) => emit(state.copyWith(phase: CancellationPhase.ready, preview: p)),
      (f) => emit(state.copyWith(phase: CancellationPhase.failure, failure: f)),
    );
  }

  Future<void> confirm() async {
    if (state.phase != CancellationPhase.ready) return;
    emit(state.copyWith(phase: CancellationPhase.cancelling, failure: null));
    final result = await _cancel();
    result.when(
      (url) => emit(
        url == null
            ? state.copyWith(phase: CancellationPhase.done)
            : state.copyWith(phase: CancellationPhase.redirect, portalUrl: url),
      ),
      (f) => emit(state.copyWith(phase: CancellationPhase.failure, failure: f)),
    );
  }
}
