import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

part 'subscriptions_state.freezed.dart';

/// Home of the app: profile, fee and Claude accounts, loaded together. The
/// last good data stays while a refresh runs or fails. `copyWith` with
/// `null` clears a field; leaving it out keeps it.
@freezed
abstract class SubscriptionsState with _$SubscriptionsState {
  const factory SubscriptionsState({
    @Default(RequestStatus.initial) RequestStatus status,
    MemberProfile? profile,
    MembershipSubscription? membership,

    /// Every Claude account of the member (S-6).
    ClaudeAccounts? claude,

    /// When the three parts were last all loaded successfully.
    DateTime? lastUpdated,
    Failure? failure,

    /// The Claude accounts (live Stripe) failed on the last load while the
    /// rest loaded. The fee still shows; only the Claude band says it failed.
    Failure? claudeFailure,
  }) = _SubscriptionsState;

  const SubscriptionsState._();

  /// The fee and the profile: enough to show the tab. The Claude accounts
  /// are their own part, so a Stripe outage does not blank the fee.
  bool get hasData => profile != null && membership != null;

  /// The Claude accounts could not be read and no older copy is on screen.
  bool get claudeMissing => claude == null && claudeFailure != null;

  /// First load, nothing to show yet.
  bool get isLoading => status.isLoading && !hasData;

  /// Refreshing while old data is shown.
  bool get isRefreshing => status.isLoading && hasData;

  /// Data to show (possibly old).
  bool get isReady => hasData;

  /// Nothing to show and the load failed.
  bool get isError => status.isFailure && !hasData;

  /// Showing old data because the last refresh failed. Claude failing alone
  /// is not "old data": its band says so instead.
  bool get isStale =>
      status.isFailure &&
      hasData &&
      !(failure == null && claudeFailure != null);
}
