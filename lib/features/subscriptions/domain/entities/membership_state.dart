import 'package:multitec_app/core/utils/clock.dart';

/// Days before the end of the paid year when the app starts asking to renew.
const int expiringThresholdDays = 30;

enum MembershipState {
  /// Paid and nothing to do.
  active,

  /// Paid year ends in 30 days or less and will not renew by itself.
  expiring,

  /// Paid year ended.
  expired,

  /// Paid, waiting for the board (up to 48 h).
  pendingApproval,

  /// Paid, more than 30 days left, but automatic renewal is off.
  noAutoRenew,

  /// The last charge failed; access continues while the card is fixed.
  paymentFailed,

  /// Not a member (visitor).
  notMember;

  /// Single place where the state is decided, for every data source.
  static MembershipState derive({
    required DateTime now,
    required bool isMember,
    required bool autoRenew,
    DateTime? paidUntil,
    bool pendingApproval = false,
    bool paymentFailed = false,
  }) {
    if (pendingApproval) return MembershipState.pendingApproval;
    if (paymentFailed && isMember) return MembershipState.paymentFailed;
    if (paidUntil == null) {
      return isMember ? MembershipState.expired : MembershipState.notMember;
    }
    final left = paidUntil.daysSince(now);
    if (left < 0) return MembershipState.expired;
    if (!autoRenew) {
      return left <= expiringThresholdDays
          ? MembershipState.expiring
          : MembershipState.noAutoRenew;
    }
    return MembershipState.active;
  }

  /// The member can use member-only services.
  bool get grantsAccess =>
      this == active ||
      this == expiring ||
      this == noAutoRenew ||
      this == paymentFailed;

  /// The renew action makes sense.
  bool get canRenew =>
      this == expiring || this == expired || this == noAutoRenew;
}
