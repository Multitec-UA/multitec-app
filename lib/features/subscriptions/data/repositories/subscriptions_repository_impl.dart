import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class SubscriptionsRepositoryImpl implements SubscriptionsRepository {
  SubscriptionsRepositoryImpl(
    this._dataSource,
    this._clock, {
    String? Function()? devicePhoto,
  }) : _devicePhoto = devicePhoto;

  final SubscriptionsRemoteDataSource _dataSource;
  final Clock _clock;

  /// The phone's Google photo (Firebase `photoURL`); null on the web.
  final String? Function()? _devicePhoto;

  /// The `/v1/me` request running now, if any.
  Future<MeDto>? _meInFlight;

  /// What `/v1/me` stands for when the server answers `not_member`. No
  /// `features`: the server does nothing more for this account, so every
  /// action button stays hidden.
  static const _notMemberMe = <String, dynamic>{
    'role': 'visitor',
    'state': 'visitor',
    'email_domain': 'multitecua.com',
  };

  /// A `not_member` account has no application either.
  static const _notMemberApplication = <String, dynamic>{'state': null};

  /// `not_member`: no accounts, and the band says why none can be added,
  /// the same answer the web gives a visitor.
  static const _notMemberClaude = <String, dynamic>{
    'seats': <Object>[],
    'can_add': false,
    'add_blocked': 'not_member',
  };

  /// [request], or [fallback] when the server says `not_member`
  /// ([SubscriptionsRemoteDataSource.isNotMember]). On api.multitecua.com
  /// (the phone) an account that is in no member feed and not on the board
  /// list gets that refusal on every personal path (server README, audit R2
  /// security 3). For the app that person is a visitor, as on the web: the
  /// visitor screens, not an error. Every other error goes on to
  /// [guardAsync].
  static Future<T> _orIfNotMember<T>(
    Future<T> request,
    T Function() fallback,
  ) =>
      // `then` gives a `Future<T>` the fallback fits, whatever subtype of
      // future [request] is.
      request
          .then<T>((value) => value)
          .catchError(
            (Object _) => fallback(),
            test: SubscriptionsRemoteDataSource.isNotMember,
          );

  /// `/v1/me`, once for every caller that asks while it runs: the profile
  /// and the membership load together and both need it. Nothing is kept
  /// after it ends, so the next read asks the server again. A `not_member`
  /// answer is the visitor for every waiting caller.
  Future<MeDto> _me() => _meInFlight ??= _orIfNotMember(
    _dataSource.getMe(),
    () => MeDto.fromJson(_notMemberMe),
  ).whenComplete(() => _meInFlight = null);

  @override
  Future<Result<MemberProfile, Failure>> getProfile() => guardAsync(() async {
    final me = await _me();
    final device = _devicePhoto?.call();
    return me.toDomain(
      devicePhoto: device != null && device.startsWith('https://')
          ? device
          : null,
    );
  }, hint: 'SubscriptionsRepository.getProfile');

  /// A member reads the fee; a visitor only has an application.
  Future<({MeDto me, MembershipSubscription membership})> _membership() async {
    final me = await _me();
    final dto = me.role.isMember
        ? await _dataSource.getMembership()
        : (await _orIfNotMember(
            _dataSource.getMembershipApplication(),
            () => MembershipApplicationDto.fromJson(_notMemberApplication),
          )).toMembership();
    return (me: me, membership: dto.toDomain(me: me, now: _clock()));
  }

  @override
  Future<Result<MembershipSubscription, Failure>> getMembership() => guardAsync(
    () async => (await _membership()).membership,
    hint: 'SubscriptionsRepository.getMembership',
  );

  @override
  Future<Result<RenewalQuote, Failure>> quoteRenewal() => guardAsync(() async {
    final m = (await _membership()).membership;
    return RenewalQuote.compute(
      now: _clock(),
      amountCents: m.amountCents,
      currency: m.currency,
      paidUntil: m.paidUntil,
    );
  }, hint: 'SubscriptionsRepository.quoteRenewal');

  @override
  Future<Result<Uri, Failure>> startRenewal() => guardAsync(
    () async => (await _dataSource.startRenewal()).toDomain(),
    hint: 'SubscriptionsRepository.startRenewal',
  );

  @override
  Future<Result<Uri, Failure>> openBillingPortal() => guardAsync(
    () async => (await _dataSource.openBillingPortal()).toDomain(),
    hint: 'SubscriptionsRepository.openBillingPortal',
  );

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() =>
      guardAsync(() async {
        final info = await _dataSource.getCancelInfo();
        final me = await _me();
        return info.toDomain(memberUntil: me.memberUntil, now: _clock());
      }, hint: 'SubscriptionsRepository.previewCancellation');

  @override
  Future<Result<Uri?, Failure>> cancel({CancelReason? reason}) =>
      guardAsync<Uri?>(
        () async =>
            (await _dataSource.cancelMembership(reason: reason)).toDomain(),
        hint: 'SubscriptionsRepository.cancel',
      );

  @override
  Future<Result<Uri?, Failure>> resumeMembership() => guardAsync<Uri?>(
    () async => (await _dataSource.resumeMembership()).toDomain(),
    hint: 'SubscriptionsRepository.resumeMembership',
  );

  @override
  Future<Result<Uri, Failure>> joinUrl() => guardAsync(
    () async => (await _dataSource.join()).toDomain(),
    hint: 'SubscriptionsRepository.joinUrl',
  );

  @override
  Future<Result<Unit, Failure>> joinClaudeWaitlist() => guardAsync(() async {
    (await _dataSource.joinClaudeWaitlist()).toDomain();
    return unit;
  }, hint: 'SubscriptionsRepository.joinClaudeWaitlist');

  // ---- Claude accounts (S-6) ----

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() => guardAsync(
    () async => (await _orIfNotMember(
      _dataSource.getClaudeAccounts(),
      () => ClaudeAccountsDto.fromJson(_notMemberClaude),
    )).toDomain(),
    hint: 'SubscriptionsRepository.getClaudeAccounts',
  );

  @override
  Future<Result<Uri, Failure>> addClaudeAccount(ClaudeTier tier) => guardAsync(
    () async => (await _dataSource.addClaudeAccount(tier)).toDomain(tier),
    hint: 'SubscriptionsRepository.addClaudeAccount',
  );

  @override
  Future<Result<Uri?, Failure>> cancelClaudeAccount(String id) =>
      guardAsync<Uri?>(
        () async => (await _dataSource.cancelClaudeAccount(id)).toDomain(),
        hint: 'SubscriptionsRepository.cancelClaudeAccount',
      );

  @override
  Future<Result<Uri?, Failure>> resumeClaudeAccount(String id) =>
      guardAsync<Uri?>(
        () async => (await _dataSource.resumeClaudeAccount(id)).toDomain(),
        hint: 'SubscriptionsRepository.resumeClaudeAccount',
      );

  @override
  Future<Result<Uri, Failure>> claudeAccountPortal(String id) => guardAsync(
    () async => (await _dataSource.claudeAccountPortal(id)).toDomain(),
    hint: 'SubscriptionsRepository.claudeAccountPortal',
  );
}
