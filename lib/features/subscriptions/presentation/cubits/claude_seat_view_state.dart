import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

part 'claude_seat_view_state.freezed.dart';

enum SeatAction { idle, requesting, cancelling, resuming }

/// A change the member finishes in a Stripe page, because the server could
/// not make it itself.
enum SeatInStripe { none, cancel, resume }

@freezed
abstract class ClaudeSeatViewState with _$ClaudeSeatViewState {
  const factory ClaudeSeatViewState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(SeatAction.idle) SeatAction action,
    @Default(ClaudeTier.standard) ClaudeTier selectedTier,
    ClaudeSeat? seat,

    /// Payment or portal page to open after an action.
    Uri? redirectUrl,

    /// What the member is finishing in the Stripe page at [redirectUrl].
    @Default(SeatInStripe.none) SeatInStripe inStripe,
    Failure? failure,
  }) = _ClaudeSeatViewState;
}
