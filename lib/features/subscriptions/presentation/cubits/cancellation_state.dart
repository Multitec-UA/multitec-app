import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';

part 'cancellation_state.freezed.dart';

enum CancellationPhase {
  initial,
  loadingPreview,
  ready,
  cancelling,

  /// Done, nothing else to do.
  done,

  /// Turning the renewal back on.
  resuming,

  /// Renewal is on again.
  resumed,

  /// The cancellation is finished in the Stripe page at
  /// [CancellationState.portalUrl].
  redirect,

  /// Turning the renewal back on is finished in the Stripe page at
  /// [CancellationState.portalUrl].
  resumeRedirect,
  failure,
}

@freezed
abstract class CancellationState with _$CancellationState {
  const factory CancellationState({
    @Default(CancellationPhase.initial) CancellationPhase phase,
    CancellationPreview? preview,
    Uri? portalUrl,
    Failure? failure,

    /// Optional reason, sent with the cancellation and stored without a name.
    CancelReason? reason,
  }) = _CancellationState;
}
