import 'dart:io' show SocketException;

import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/cancel_info_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';

const int _feeCents = 1200;

/// The demo build's mt-app-api: fake data with invented names only, driven
/// by the [DemoScenarioStore]. Dates are relative to the injected clock, so
/// the same scenario always looks the same. What the member does (cancel,
/// resume, Claude accounts) lasts until the scenario changes.
///
/// `claude` fixes the Claude accounts shown (`?claude=<DemoClaude>` in the
/// demo web build) and `showPhoto` false shows the silhouette (`?photo=0`);
/// the service locator reads both from the address once.
class SubscriptionsMockDataSource implements SubscriptionsRemoteDataSource {
  SubscriptionsMockDataSource(
    this._scenario,
    this._clock, {
    DemoClaude? claude,
    bool showPhoto = true,
  }) : _forcedClaude = claude,
       _showPhoto = showPhoto {
    _scenario.addListener(_reset);
  }

  final DemoScenarioStore _scenario;
  final Clock _clock;
  final DemoClaude? _forcedClaude;
  final bool _showPhoto;

  // Actions the user took in this demo session, undone when the scenario
  // changes.
  bool _membershipCancelled = false;

  /// The Claude accounts shown (S-6): the one asked for at start-up, else
  /// derived from the scenario.
  late final DemoClaudeAccounts _claude = DemoClaudeAccounts(_claudeKind());

  /// Tests and the demo pick the Claude state here.
  DemoClaudeAccounts get claudeDemo => _claude;

  /// What the last cancellation said (demo and tests).
  CancelReason? lastCancelReason;

  bool waitlisted = false;

  DemoClaude _claudeKind() =>
      _forcedClaude ??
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
  }

  void dispose() => _scenario.removeListener(_reset);

  DemoScenario get _s => _scenario.value;

  bool get _visitor =>
      _s == DemoScenario.notMember ||
      _s == DemoScenario.applicationRejected ||
      _s == DemoScenario.applicationRefunded;

  var _loaded = false;

  /// Demo only: reads fail once the first load is done and the store was
  /// told to simulate being offline.
  void _failIfOffline() {
    if (_scenario.isOffline && _loaded) {
      throw const SocketException('Demo: simulated offline');
    }
  }

  DateTime _daysFromNow(int days) =>
      _clock().dateOnly.add(Duration(days: days));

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

  DateTime? get _paidUntil {
    final left = _daysLeft;
    return left == null ? null : _daysFromNow(left);
  }

  InvoiceDto _invoice(String id, int daysAgo) => InvoiceDto(
    id: id,
    issuedAt: _daysFromNow(-daysAgo),
    amountCents: _feeCents,
    pdfUrl: 'https://example.invalid/invoices/$id.pdf',
  );

  static const _demoPage = PageUrlDto(url: 'https://example.invalid/demo');

  @override
  Future<MeDto> getMe() async {
    _failIfOffline();
    return MeDto(
      firstName: 'Lucía',
      role: switch (_s) {
        _ when _visitor => MemberRole.visitor,
        DemoScenario.junta => MemberRole.junta,
        _ => MemberRole.socio,
      },
      memberUntil: _paidUntil,
      emailDomain: _visitor ? 'gmail.com' : 'multitecua.com',
      number: _visitor ? null : 1042,
      name: 'Lucía Martín',
      photoUrl: _showPhoto ? 'asset:assets/pngs/avatar_demo.png' : null,
      changePhotoUrl: 'https://myaccount.google.com/personal-info',
    );
  }

  @override
  Future<MembershipDto> getMembership() async {
    _failIfOffline();
    _loaded = true;
    final left = _daysLeft;
    final paidUntil = _paidUntil;
    final autoRenew =
        !_membershipCancelled &&
        (_s == DemoScenario.active ||
            _s == DemoScenario.feePaymentFailed ||
            _s == DemoScenario.seatPaymentFailed ||
            _s == DemoScenario.programmeFull ||
            _s == DemoScenario.junta ||
            _s == DemoScenario.pendingApproval);
    final pending = _s == DemoScenario.pendingApproval;
    return MembershipDto(
      nextCharge: paidUntil,
      cancelAtPeriodEnd: !autoRenew,
      startedAt: paidUntil == null
          ? (pending ? _daysFromNow(-1) : null)
          : _daysFromNow(-(730 - (left ?? 0))),
      invoices: pending
          ? [_invoice('in_demo_new', 1)]
          : [
              _invoice('in_demo_2026', 365 - (left ?? 0)),
              _invoice('in_demo_2025', 730 - (left ?? 0)),
            ],
      application: pending ? 'pending' : 'approved',
      paymentFailed: _s == DemoScenario.feePaymentFailed,
      hoursLeft: pending ? 36 : null,
    );
  }

  @override
  Future<MembershipApplicationDto> getMembershipApplication() async {
    _failIfOffline();
    _loaded = true;
    return MembershipApplicationDto(
      state: switch (_s) {
        DemoScenario.applicationRejected => 'rejected',
        DemoScenario.applicationRefunded => 'refunded',
        _ => null,
      },
    );
  }

  @override
  Future<CancelInfoDto> getCancelInfo() async {
    final left = _daysLeft ?? 0;
    const benefits = [
      MembershipBenefit.memberAccess,
      MembershipBenefit.workspaceAccount,
      MembershipBenefit.driveFiles,
      MembershipBenefit.events,
    ];
    return CancelInfoDto(
      accessUntil: _daysFromNow(left < 0 ? 0 : left),
      kept: [for (final b in benefits) b.name],
      lost: [for (final b in benefits) b.name],
      unaffected: [MembershipBenefit.claudeSeat.name],
    );
  }

  @override
  Future<PageUrlDto> startRenewal() async => _demoPage;

  @override
  Future<PageUrlDto> openBillingPortal() async => _demoPage;

  @override
  Future<PageUrlDto> join() async => _demoPage;

  @override
  Future<RedirectDto> cancelMembership({CancelReason? reason}) async {
    _membershipCancelled = true;
    lastCancelReason = reason;
    return const RedirectDto();
  }

  @override
  Future<RedirectDto> resumeMembership() async {
    _membershipCancelled = false;
    return const RedirectDto();
  }

  @override
  Future<RedirectDto> joinClaudeWaitlist() async {
    waitlisted = true;
    return const RedirectDto();
  }

  // ---- Claude accounts (S-6) ----

  @override
  Future<ClaudeAccountsDto> getClaudeAccounts() async {
    _failIfOffline();
    return _claude.build(_clock());
  }

  @override
  Future<CheckoutDto> addClaudeAccount(ClaudeTier tier) async => CheckoutDto(
    checkoutUrl:
        'https://claude.multitecua.com/?lang=es'
        '&tier=${claudeTierKey(tier)}',
  );

  @override
  Future<RedirectDto> cancelClaudeAccount(String id) async {
    _claude.setCancelled(id, value: true);
    return const RedirectDto();
  }

  @override
  Future<RedirectDto> resumeClaudeAccount(String id) async {
    _claude.setCancelled(id, value: false);
    return const RedirectDto();
  }

  @override
  Future<PageUrlDto> claudeAccountPortal(String id) async => _demoPage;
}
