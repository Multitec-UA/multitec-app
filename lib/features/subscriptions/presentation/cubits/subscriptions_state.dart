import 'package:flutter/foundation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

const Object _keep = Object();

/// Home of the app: profile, fee and Claude accounts, loaded together. The
/// last good data stays while a refresh runs or fails.
@immutable
class SubscriptionsState {
  const SubscriptionsState({
    this.status = RequestStatus.initial,
    this.profile,
    this.membership,
    this.claude,
    this.lastUpdated,
    this.failure,
    this.claudeFailure,
  });

  final RequestStatus status;
  final MemberProfile? profile;
  final MembershipSubscription? membership;

  /// Every Claude account of the member (S-6).
  final ClaudeAccounts? claude;

  /// When the three parts were last all loaded successfully.
  final DateTime? lastUpdated;
  final Failure? failure;

  /// The Claude accounts (live Stripe) failed on the last load while the
  /// rest loaded. The fee still shows; only the Claude band says it failed.
  final Failure? claudeFailure;

  /// Passing `null` clears a field; leaving it out keeps it.
  SubscriptionsState copyWith({
    RequestStatus? status,
    Object? profile = _keep,
    Object? membership = _keep,
    Object? claude = _keep,
    Object? lastUpdated = _keep,
    Object? failure = _keep,
    Object? claudeFailure = _keep,
  }) => SubscriptionsState(
    status: status ?? this.status,
    profile: identical(profile, _keep)
        ? this.profile
        : profile as MemberProfile?,
    membership: identical(membership, _keep)
        ? this.membership
        : membership as MembershipSubscription?,
    claude: identical(claude, _keep) ? this.claude : claude as ClaudeAccounts?,
    lastUpdated: identical(lastUpdated, _keep)
        ? this.lastUpdated
        : lastUpdated as DateTime?,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    claudeFailure: identical(claudeFailure, _keep)
        ? this.claudeFailure
        : claudeFailure as Failure?,
  );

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

  @override
  bool operator ==(Object other) =>
      other is SubscriptionsState &&
      other.status == status &&
      other.profile == profile &&
      other.membership == membership &&
      other.claude == claude &&
      other.lastUpdated == lastUpdated &&
      other.failure == failure &&
      other.claudeFailure == claudeFailure;

  @override
  int get hashCode => Object.hash(
    status,
    profile,
    membership,
    claude,
    lastUpdated,
    failure,
    claudeFailure,
  );
}
