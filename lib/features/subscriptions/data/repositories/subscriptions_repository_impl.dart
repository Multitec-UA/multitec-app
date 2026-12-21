import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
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

  /// `/v1/me`, once for every caller that asks while it runs: the profile
  /// and the membership load together and both need it. Nothing is kept
  /// after it ends, so the next read asks the server again.
  Future<MeDto> _me() => _meInFlight ??= _dataSource.getMe().whenComplete(
    () => _meInFlight = null,
  );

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
        : (await _dataSource.getMembershipApplication()).toMembership();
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
    () async => (await _dataSource.getClaudeAccounts()).toDomain(),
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
