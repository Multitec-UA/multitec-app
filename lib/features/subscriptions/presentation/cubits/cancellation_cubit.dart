import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_state.dart';

class CancellationCubit extends SafeCubit<CancellationState> {
  CancellationCubit(this._preview, this._cancel, [this._resume])
    : super(const CancellationState());

  final PreviewCancellationUseCase _preview;
  final CancelMembershipUseCase _cancel;
  final ResumeMembershipUseCase? _resume;

  /// The reason the member picked, or null to send none.
  void setReason(CancelReason? reason) => emit(state.copyWith(reason: reason));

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
    final result = await _cancel(reason: state.reason);
    result.when(
      (url) => emit(
        url == null
            ? state.copyWith(phase: CancellationPhase.done)
            : state.copyWith(phase: CancellationPhase.redirect, portalUrl: url),
      ),
      (f) => emit(state.copyWith(phase: CancellationPhase.failure, failure: f)),
    );
  }

  /// "Reactivar": keeps the fee after cancelling.
  Future<void> resume() async {
    final resume = _resume;
    if (resume == null || state.phase != CancellationPhase.done) return;
    emit(state.copyWith(phase: CancellationPhase.resuming, failure: null));
    final result = await resume();
    result.when(
      (url) => emit(
        url == null
            ? state.copyWith(phase: CancellationPhase.resumed)
            : state.copyWith(
                phase: CancellationPhase.resumeRedirect,
                portalUrl: url,
              ),
      ),
      (f) => emit(state.copyWith(phase: CancellationPhase.done, failure: f)),
    );
  }
}
