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
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

const _fail = NetworkFailure(code: 'network_error');

/// Test double: fails always (no [inner]) or when asked, otherwise delegates.
class FailingRepository implements SubscriptionsRepository {
  FailingRepository({this.inner}) : failing = inner == null;

  final SubscriptionsRepository? inner;
  bool failing;
  bool failSeat = false;

  /// When set, cancel answers "finish in this Stripe page".
  Uri? cancelUri;

  /// When set, resume answers "finish in this Stripe page".
  Uri? resumeUri;

  SubscriptionsRepository get _in => inner!;

  Future<Result<T, Failure>> _run<T extends Object>(
    Future<Result<T, Failure>> Function() ok,
  ) async => failing ? const Error(_fail) : ok();

  @override
  Future<Result<MemberProfile, Failure>> getProfile() =>
      _run(() => _in.getProfile());

  @override
  Future<Result<MembershipSubscription, Failure>> getMembership() =>
      _run(() => _in.getMembership());

  @override
  Future<Result<ClaudeSeat, Failure>> getClaudeSeat() => failSeat
      ? Future.value(const Error(_fail))
      : _run(() => _in.getClaudeSeat());

  @override
  Future<Result<RenewalQuote, Failure>> quoteRenewal() =>
      _run(() => _in.quoteRenewal());

  @override
  Future<Result<Uri, Failure>> startRenewal() => _run(() => _in.startRenewal());

  @override
  Future<Result<Uri, Failure>> openBillingPortal() =>
      _run(() => _in.openBillingPortal());

  @override
  Future<Result<Uri, Failure>> openSeatPortal() =>
      _run(() => _in.openSeatPortal());

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() =>
      _run(() => _in.previewCancellation());

  @override
  Future<Result<Uri?, Failure>> cancel({CancelReason? reason}) async {
    if (failing) return const Error(_fail);
    if (cancelUri != null) return Success(cancelUri);
    return _in.cancel(reason: reason);
  }

  @override
  Future<Result<Uri, Failure>> joinUrl() => _run(() => _in.joinUrl());

  @override
  Future<Result<Uri, Failure>> requestClaudeSeat(ClaudeTier tier) =>
      _run(() => _in.requestClaudeSeat(tier));

  @override
  Future<Result<Uri?, Failure>> cancelClaudeSeat() async {
    if (failing) return const Error(_fail);
    if (cancelUri != null) return Success(cancelUri);
    return _in.cancelClaudeSeat();
  }

  @override
  Future<Result<Uri?, Failure>> resumeMembership() async {
    if (failing) return const Error(_fail);
    if (resumeUri != null) return Success(resumeUri);
    return _in.resumeMembership();
  }

  @override
  Future<Result<Uri?, Failure>> resumeClaudeSeat() async {
    if (failing) return const Error(_fail);
    if (resumeUri != null) return Success(resumeUri);
    return _in.resumeClaudeSeat();
  }

  @override
  Future<Result<Unit, Failure>> joinClaudeWaitlist() =>
      failing ? Future.value(const Error(_fail)) : _in.joinClaudeWaitlist();

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() => failSeat
      ? Future.value(const Error(_fail))
      : _run(() => _in.getClaudeAccounts());

  @override
  Future<Result<Uri, Failure>> addClaudeAccount(ClaudeTier tier) =>
      _run(() => _in.addClaudeAccount(tier));

  @override
  Future<Result<Uri?, Failure>> cancelClaudeAccount(String id) async =>
      failing ? const Error(_fail) : _in.cancelClaudeAccount(id);

  @override
  Future<Result<Uri?, Failure>> resumeClaudeAccount(String id) async =>
      failing ? const Error(_fail) : _in.resumeClaudeAccount(id);

  @override
  Future<Result<Uri, Failure>> claudeAccountPortal(String id) =>
      _run(() => _in.claudeAccountPortal(id));
}
