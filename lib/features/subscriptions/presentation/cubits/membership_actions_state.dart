import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';

part 'membership_actions_state.freezed.dart';

/// Fee actions that end in a Stripe page.
enum MembershipAction { billingPortal, join }

@freezed
abstract class MembershipActionsState with _$MembershipActionsState {
  const factory MembershipActionsState({
    @Default(RequestStatus.initial) RequestStatus status,
    MembershipAction? action,

    /// The page to open in the browser.
    Uri? redirect,
    Failure? failure,
  }) = _MembershipActionsState;
}
