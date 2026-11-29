import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/invoice.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

const int _feeCents = 1200;
const int _seatStandardCents = 4500;
const int _seatPremiumCents = 9000;
const String _eur = 'EUR';

/// Fake data with invented names only. Dates are relative to the injected
/// clock, so the same scenario always looks the same.
class DemoSubscriptionsRepository implements SubscriptionsRepository {
  DemoSubscriptionsRepository(this._scenario, this._clock) {
    _scenario.addListener(_reset);
  }

  final DemoScenarioStore _scenario;
  final Clock _clock;

  // Actions the user took in this demo session, undone when the scenario
  // changes.
  bool _membershipCancelled = false;
  ClaudeSeatState? _seatOverride;
  ClaudeTier? _seatTierOverride;

  /// The Claude accounts shown (S-6): `?claude=<DemoClaude>` in the demo web
  /// build, else derived from the scenario.
  late final DemoClaudeAccounts _claude = DemoClaudeAccounts(_claudeKind());

  /// Tests and the demo pick the Claude state here.
  DemoClaudeAccounts get claudeDemo => _claude;

  DemoClaude _claudeKind() =>
      DemoClaude.fromName(Uri.base.queryParameters['claude']) ??
      switch (_s) {
        DemoScenario.seatPaymentFailed => DemoClaude.failed,
        DemoScenario.programmeFull => DemoClaude.full,
        _ when _visitor => DemoClaude.none,
        DemoScenario.pendingApproval => DemoClaude.none,
        _ => DemoClaude.two,
      };

  void _reset() {
    _claude.kind = _claudeKind();
    _membershipCancelled = false;
    _seatOverride = null;
    _seatTierOverride = null;
  }

  void dispose() => _scenario.removeListener(_reset);

  DemoScenario get _s => _scenario.value;

  bool get _visitor =>
      _s == DemoScenario.notMember ||
      _s == DemoScenario.applicationRejected ||
      _s == DemoScenario.applicationRefunded;

  var _loaded = false;

  /// Demo only: reads fail once the first load is done and `offline` is set.
  bool get _down => _scenario.offline && _loaded;

  Error<T, Failure> _offline<T extends Object>() =>
      const Error(NetworkFailure(code: 'network_error'));

  DateTime _daysFromNow(int days) =>
      _clock().dateOnly.add(Duration(days: days));

  Invoice _invoice(String id, int daysAgo) => Invoice(
    id: id,
    issuedAt: _daysFromNow(-daysAgo),
    amountCents: _feeCents,
    currency: _eur,
    pdfUrl: Uri.parse('https://example.invalid/invoices/$id.pdf'),
  );

  @override
  Future<Result<MemberProfile, Failure>> getProfile() async {
    if (_down) return _offline();
    return Success(
      MemberProfile(
        firstName: 'Lucía',
        role: switch (_s) {
          _ when _visitor => MemberRole.visitor,
          DemoScenario.junta => MemberRole.junta,
          _ => MemberRole.socio,
        },
        emailDomain: _visitor ? 'gmail.com' : 'multitecua.com',
        memberNumber: _visitor ? null : 1042,
        fullName: 'Lucía Martín',
        // `?photo=0` shows the silhouette.
        photoUrl: Uri.base.queryParameters['photo'] == '0'
            ? null
            : 'asset:assets/pngs/avatar_demo.png',
        changePhotoUrl: 'https://myaccount.google.com/personal-info',
      ),
    );
  }

  /// Days left in the paid year for each scenario (null: no paid year).
  int? get _daysLeft => switch (_s) {
    DemoScenario.active ||
    DemoScenario.seatPaymentFailed ||
    DemoScenario.programmeFull => 165,
    DemoScenario.feePaymentFailed => 30,
    DemoScenario.junta => 240,
    DemoScenario.expiring => 12,
    DemoScenario.expired => -9,
    DemoScenario.noAutoRenew => 200,
    DemoScenario.pendingApproval ||
    DemoScenario.notMember ||
    DemoScenario.applicationRejected ||
    DemoScenario.applicationRefunded => null,
  };

  @override
  Future<Result<MembershipSubscription, Failure>> getMembership() async {
    if (_down) return _offline();
    _loaded = true;
    final now = _clock();
    final left = _daysLeft;
    final paidUntil = left == null ? null : _daysFromNow(left);
    final autoRenew =
        !_membershipCancelled &&
        (_s == DemoScenario.active ||
            _s == DemoScenario.feePaymentFailed ||
            _s == DemoScenario.seatPaymentFailed ||
            _s == DemoScenario.programmeFull ||
            _s == DemoScenario.junta ||
            _s == DemoScenario.pendingApproval);
    final state = MembershipState.derive(
      now: now,
      isMember: !_visitor,
      autoRenew: autoRenew,
      paidUntil: paidUntil,
      pendingApproval: _s == DemoScenario.pendingApproval,
      paymentFailed: _s == DemoScenario.feePaymentFailed,
    );
    final invoices = switch (_s) {
      _ when _visitor => <Invoice>[],
      DemoScenario.pendingApproval => [_invoice('in_demo_new', 1)],
      _ => [
        _invoice('in_demo_2026', 365 - (left ?? 0)),
        _invoice('in_demo_2025', 730 - (left ?? 0)),
      ],
    };
    return Success(
      MembershipSubscription(
        state: state,
        amountCents: _feeCents,
        currency: _eur,
        autoRenew: autoRenew,
        paidUntil: paidUntil,
        startedAt: paidUntil == null
            ? (_s == DemoScenario.pendingApproval ? _daysFromNow(-1) : null)
            : _daysFromNow(-(730 - (left ?? 0))),
        nextChargeAt: autoRenew ? paidUntil : null,
        lastPayment: invoices.isEmpty ? null : invoices.first,
        invoices: invoices,
        application: switch (_s) {
          DemoScenario.pendingApproval => ApplicationOutcome.pending,
          DemoScenario.applicationRejected => ApplicationOutcome.rejected,
          DemoScenario.applicationRefunded => ApplicationOutcome.refunded,
          _ when _visitor => null,
          _ => ApplicationOutcome.approved,
        },
        applicationHoursLeft: _s == DemoScenario.pendingApproval ? 36 : null,
      ),
    );
  }

  @override
  Future<Result<ClaudeSeat, Failure>> getClaudeSeat() async {
    if (_down) return _offline();
    final now = _clock();
    final state =
        _seatOverride ??
        switch (_s) {
          DemoScenario.active ||
          DemoScenario.feePaymentFailed ||
          DemoScenario.noAutoRenew ||
          DemoScenario.junta => ClaudeSeatState.active,
          DemoScenario.expiring => ClaudeSeatState.cancelling,
          DemoScenario.expired => ClaudeSeatState.cancelled,
          DemoScenario.pendingApproval => ClaudeSeatState.requested,
          DemoScenario.seatPaymentFailed => ClaudeSeatState.paymentFailed,
          DemoScenario.notMember ||
          DemoScenario.programmeFull ||
          DemoScenario.applicationRejected ||
          DemoScenario.applicationRefunded => ClaudeSeatState.none,
        };
    final tier = state == ClaudeSeatState.none
        ? null
        : (_seatTierOverride ??
              (_s == DemoScenario.junta
                  ? ClaudeTier.premium
                  : ClaudeTier.standard));
    final price = tier == null
        ? null
        : (tier == ClaudeTier.premium ? _seatPremiumCents : _seatStandardCents);
    return Success(
      ClaudeSeat(
        state: state,
        tier: tier,
        monthlyPriceCents: price,
        currency: _eur,
        capacity: ProgrammeCapacity(
          free: _s == DemoScenario.programmeFull ? 0 : 23,
          total: 150,
        ),
        nextChargeAt:
            (state == ClaudeSeatState.active ||
                state == ClaudeSeatState.paymentFailed)
            ? ClaudeSeat.nextCharge(now)
            : null,
        accessUntil: state == ClaudeSeatState.cancelling
            ? ClaudeSeat.endIfCancelled(now, null)
            : null,
        tierPriceCents: const {
          ClaudeTier.standard: _seatStandardCents,
          ClaudeTier.premium: _seatPremiumCents,
        },
      ),
    );
  }

  @override
  Future<Result<RenewalQuote, Failure>> quoteRenewal() async {
    final left = _daysLeft;
    return Success(
      RenewalQuote.compute(
        now: _clock(),
        amountCents: _feeCents,
        currency: _eur,
        paidUntil: left == null ? null : _daysFromNow(left),
      ),
    );
  }

  Uri get _demoPage => Uri.parse('https://example.invalid/demo');

  @override
  Future<Result<Uri, Failure>> startRenewal() async => Success(_demoPage);

  @override
  Future<Result<Uri, Failure>> openBillingPortal() async => Success(_demoPage);

  @override
  Future<Result<Uri, Failure>> openSeatPortal() async => Success(_demoPage);

  @override
  Future<Result<Uri, Failure>> joinUrl() async => Success(_demoPage);

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() async {
    final left = _daysLeft ?? 0;
    return Success(
      CancellationPreview(
        accessUntil: _daysFromNow(left < 0 ? 0 : left),
        kept: const [
          MembershipBenefit.memberAccess,
          MembershipBenefit.workspaceAccount,
          MembershipBenefit.driveFiles,
          MembershipBenefit.events,
        ],
        lost: const [
          MembershipBenefit.memberAccess,
          MembershipBenefit.workspaceAccount,
          MembershipBenefit.driveFiles,
          MembershipBenefit.events,
        ],
        unaffected: const [MembershipBenefit.claudeSeat],
      ),
    );
  }

  @override
  Future<Result<Uri?, Failure>> cancel({CancelReason? reason}) async {
    _membershipCancelled = true;
    lastCancelReason = reason;
    return const Success(null);
  }

  /// What the last cancellation said (demo and tests).
  CancelReason? lastCancelReason;

  @override
  Future<Result<Uri?, Failure>> resumeMembership() async {
    _membershipCancelled = false;
    return const Success(null);
  }

  bool waitlisted = false;

  @override
  Future<Result<Unit, Failure>> joinClaudeWaitlist() async {
    waitlisted = true;
    return const Success(unit);
  }

  @override
  Future<Result<Uri?, Failure>> resumeClaudeSeat() async {
    _seatOverride = ClaudeSeatState.active;
    return const Success(null);
  }

  @override
  Future<Result<Uri, Failure>> requestClaudeSeat(ClaudeTier tier) async {
    _seatOverride = ClaudeSeatState.requested;
    _seatTierOverride = tier;
    return Success(_demoPage);
  }

  @override
  Future<Result<Uri?, Failure>> cancelClaudeSeat() async {
    _seatOverride = ClaudeSeatState.cancelling;
    return const Success(null);
  }

  // ---- Claude accounts (S-6) ----

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() async {
    if (_down) return _offline();
    return Success(_claude.build(_clock()));
  }

  @override
  Future<Result<Uri, Failure>> addClaudeAccount(ClaudeTier tier) async =>
      Success(Uri.parse('https://claude.multitecua.com/?lang=es'));

  @override
  Future<Result<Uri?, Failure>> cancelClaudeAccount(String id) async {
    _claude.setCancelled(id, value: true);
    return const Success(null);
  }

  @override
  Future<Result<Uri?, Failure>> resumeClaudeAccount(String id) async {
    _claude.setCancelled(id, value: false);
    return const Success(null);
  }

  @override
  Future<Result<Uri, Failure>> claudeAccountPortal(String id) async =>
      Success(_demoPage);
}
