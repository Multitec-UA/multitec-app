import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';

abstract class SubscriptionsRepository {
  Future<Result<MemberProfile, Failure>> getProfile();
  Future<Result<MembershipSubscription, Failure>> getMembership();
  Future<Result<ClaudeSeat, Failure>> getClaudeSeat();

  /// What a renewal would do (dates and amount), without paying.
  Future<Result<RenewalQuote, Failure>> quoteRenewal();

  /// Address of the payment page that renews without losing days.
  Future<Result<Uri, Failure>> startRenewal();

  /// Stripe page to change card, see invoices and manage the subscription.
  Future<Result<Uri, Failure>> openBillingPortal();

  /// The same Stripe page for the Claude seat, whose card and receipts can
  /// belong to another Stripe customer than the fee.
  Future<Result<Uri, Failure>> openSeatPortal();

  Future<Result<CancellationPreview, Failure>> previewCancellation();

  /// Stops the automatic renewal. A non-null address means the member must
  /// finish in that page; null means it is already done.
  Future<Result<Uri?, Failure>> cancel({CancelReason? reason});

  /// Turns automatic renewal back on, before the paid year ends. Same
  /// contract as [cancel]: an address means "finish in Stripe".
  Future<Result<Uri?, Failure>> resumeMembership();

  /// Payment page for a visitor who wants to join.
  Future<Result<Uri, Failure>> joinUrl();

  Future<Result<Uri, Failure>> requestClaudeSeat(ClaudeTier tier);

  /// Same contract as [cancel].
  Future<Result<Uri?, Failure>> cancelClaudeSeat();

  /// Keeps a seat that was cancelling. Same contract as [cancel].
  Future<Result<Uri?, Failure>> resumeClaudeSeat();

  /// `POST /v1/claude/waitlist`: tell the member when a place opens.
  Future<Result<Unit, Failure>> joinClaudeWaitlist();

  // ---- Claude accounts, several per member (S-6) ----

  /// `GET /v1/claude/seats`: every account, totals, upcoming charges and
  /// what a new account would pay.
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts();

  /// `POST /v1/claude/seats {tier}`: claude-seats' checkout page for a first
  /// or another account.
  Future<Result<Uri, Failure>> addClaudeAccount(ClaudeTier tier);

  /// Cancels ONE account at the end of its period. Same contract as
  /// [cancel]: an address means "finish in Stripe".
  Future<Result<Uri?, Failure>> cancelClaudeAccount(String id);

  /// Keeps an account that was cancelling. Same contract as [cancel].
  Future<Result<Uri?, Failure>> resumeClaudeAccount(String id);

  /// Stripe billing portal (card and receipts) of that account's customer.
  Future<Result<Uri, Failure>> claudeAccountPortal(String id);
}
