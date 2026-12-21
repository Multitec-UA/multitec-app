import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/invoice.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

part 'membership_subscription.freezed.dart';

/// The annual Multitec fee.
@freezed
abstract class MembershipSubscription with _$MembershipSubscription {
  const factory MembershipSubscription({
    required MembershipState state,
    required int amountCents,
    required String currency,
    required bool autoRenew,
    @Default(<Invoice>[]) List<Invoice> invoices,

    /// The receipts could not be read (Stripe refused or failed): the app
    /// must not say there are none.
    @Default(false) bool invoicesUnavailable,
    DateTime? paidUntil,
    DateTime? startedAt,
    DateTime? nextChargeAt,

    /// Last day to fix a failed payment. Null when the API does not know it:
    /// the UI then shows no date.
    DateTime? graceUntil,

    /// How the application to join went; null when there is none.
    ApplicationOutcome? application,

    /// Hours the board still has, while the application is pending.
    int? applicationHoursLeft,
    Invoice? lastPayment,
  }) = _MembershipSubscription;

  const MembershipSubscription._();

  /// Whole days left in the paid year at [now]; 0 once it ended, null when
  /// there is no paid year.
  int? daysLeft(DateTime now) {
    final until = paidUntil;
    if (until == null) return null;
    final left = until.daysSince(now);
    return left < 0 ? 0 : left;
  }

  /// Days since the paid year ended (0 while it is still running).
  int daysOverdue(DateTime now) {
    final until = paidUntil;
    if (until == null) return 0;
    final late = now.daysSince(until);
    return late < 0 ? 0 : late;
  }

  /// Share of the paid year still left, 0 to 1, for the ring.
  double fractionLeft(DateTime now) {
    final left = daysLeft(now);
    if (left == null) return 0;
    return (left / 365).clamp(0, 1).toDouble();
  }
}
