import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';

part 'claude_accounts_state.freezed.dart';

/// What the member asked for last on the Claude accounts.
enum ClaudeAccountAction { add, cancel, resume, portal, waitlist }

@freezed
abstract class ClaudeAccountsState with _$ClaudeAccountsState {
  const factory ClaudeAccountsState({
    @Default(RequestStatus.initial) RequestStatus status,
    ClaudeAccountAction? action,

    /// The account the last action is about (none for add and waitlist).
    String? accountId,

    /// A page to open in the browser: a checkout, a portal, or a
    /// cancellation to finish in Stripe.
    Uri? redirect,
    Failure? failure,
  }) = _ClaudeAccountsState;

  const ClaudeAccountsState._();

  /// The account whose action is running; its buttons are off meanwhile.
  String? get busyId => status.isLoading ? accountId : null;
}
