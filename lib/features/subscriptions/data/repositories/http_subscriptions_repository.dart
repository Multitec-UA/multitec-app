import 'package:dio/dio.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/utils/clock.dart';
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

/// Talks to the planned `mt-app-api` (see docs/redesign/research/04, 5.4).
/// Nothing here creates data on GET; mutations are POST with an idempotency
/// key.
class HttpSubscriptionsRepository implements SubscriptionsRepository {
  HttpSubscriptionsRepository(
    this._api,
    this._clock, {
    ServerFeatures? features,
    String? Function()? devicePhoto,
    Options? readOptions,
  }) : _features = features,
       _devicePhoto = devicePhoto,
       _readOptions = readOptions;

  final NetworkService _api;
  final Clock _clock;
  final ServerFeatures? _features;

  /// The phone's Google photo (Firebase `photoURL`); null on the web.
  final String? Function()? _devicePhoto;

  /// Sent with every GET. The app passes the "network only" options here:
  /// the fee, the seats and what the member may do are read again after each
  /// write, and an old answer shown as the current one would say the write
  /// did nothing. A read that fails must fail.
  final Options? _readOptions;

  /// `/v1/me`, which also says which actions the server can do.
  ///
  /// On api.multitecua.com (the phone) an account that is in no member feed
  /// and not on the board list gets `403 {"code": "not_member"}` on every
  /// personal path (server README, audit R2 security 3). For the app that
  /// person is a visitor, as on the web: the visitor screens, not an error.
  Future<Map<String, dynamic>> _me() async {
    try {
      final json = await _get('/v1/me');
      _features?.updateFromJson(json['features']);
      return json;
    } on DioException catch (e) {
      if (!isNotMember(e)) rethrow;
      return notMemberMe;
    }
  }

  /// What `/v1/me` stands for when the server answers `not_member`. No
  /// `features`: the server does nothing more for this account, so every
  /// action button stays hidden.
  static const notMemberMe = <String, dynamic>{
    'role': 'visitor',
    'state': 'visitor',
    'email_domain': 'multitecua.com',
  };

  /// True for the api host's `403 {"code": "not_member"}`.
  static bool isNotMember(Object error) {
    if (error is! DioException) return false;
    final r = error.response;
    final body = r?.data;
    return r?.statusCode == 403 && body is Map && body['code'] == 'not_member';
  }

  /// [request], or [fallback] when the server says `not_member`.
  static Future<T> _orIfNotMember<T>(
    Future<T> Function() request,
    T fallback,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      if (!isNotMember(e)) rethrow;
      return fallback;
    }
  }

  Map<String, dynamic> _map(Response<dynamic> response) {
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('Expected a JSON object');
  }

  Future<Map<String, dynamic>> _get(String path) async =>
      _map(await _api.get<dynamic>(path, options: _readOptions));

  /// A write that is usually done at once. When the server cannot do it
  /// itself it answers `{action: "redirect", url}`: the member finishes in
  /// that Stripe page, and this returns its address.
  Future<Uri?> _send(String path, {Map<String, dynamic>? body}) async {
    final response = await _api.post<dynamic>(
      path,
      // Always a JSON body, so every write is `application/json`: the
      // server refuses cross-site form posts (R2-security 1).
      data: body ?? const <String, dynamic>{},
      options: Options(
        headers: {'Idempotency-Key': '${_clock().microsecondsSinceEpoch}'},
      ),
    );
    return redirectOf(response.data);
  }

  /// The Stripe page of a `{action: "redirect", url}` answer, else null.
  static Uri? redirectOf(Object? data) {
    if (data is! Map || data['action'] != 'redirect') return null;
    final url = data['url'];
    if (url is! String) throw const FormatException('Redirect without url');
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw const FormatException('Redirect to a non-https page');
    }
    return uri;
  }

  String _reasonKey(CancelReason r) => switch (r) {
    CancelReason.finishedStudies => 'finished_studies',
    CancelReason.notUsing => 'not_using',
    CancelReason.other => 'other',
  };

  Future<Uri> _post(String path, {Map<String, dynamic>? body}) async {
    final response = await _api.post<dynamic>(
      path,
      // Always a JSON body, so every write is `application/json`: the
      // server refuses cross-site form posts (R2-security 1).
      data: body ?? const <String, dynamic>{},
      options: Options(
        headers: {'Idempotency-Key': '${_clock().microsecondsSinceEpoch}'},
      ),
    );
    final url = _map(response)['url'];
    if (url is! String || url.isEmpty) {
      throw const FormatException('Missing url in response');
    }
    return Uri.parse(url);
  }

  @override
  Future<Result<MemberProfile, Failure>> getProfile() => guardAsync(() async {
    final me = MeDto.fromJson(await _me());
    final device = _devicePhoto?.call();
    return me.toDomain(
      devicePhoto: device != null && device.startsWith('https://')
          ? device
          : null,
    );
  }, hint: 'HttpSubscriptionsRepository.getProfile');

  Future<({MeDto me, MembershipSubscription membership})> _membership() async {
    final me = MeDto.fromJson(await _me());
    final membershipJson = me.role.isMember
        ? await _get('/v1/membership')
        // A `not_member` account has no application either.
        : await _orIfNotMember(
            () => _get('/v1/membership/application'),
            const <String, dynamic>{'state': null},
          );
    final dto = me.role.isMember
        ? MembershipDto.fromJson(membershipJson)
        : MembershipDto(application: membershipJson['state'] as String?);
    return (me: me, membership: dto.toDomain(me: me, now: _clock()));
  }

  @override
  Future<Result<MembershipSubscription, Failure>> getMembership() => guardAsync(
    () async => (await _membership()).membership,
    hint: 'HttpSubscriptionsRepository.getMembership',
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
  }, hint: 'HttpSubscriptionsRepository.quoteRenewal');

  @override
  Future<Result<Uri, Failure>> startRenewal() => guardAsync(
    () => _post('/v1/membership/renew'),
    hint: 'HttpSubscriptionsRepository.startRenewal',
  );

  @override
  Future<Result<Uri, Failure>> openBillingPortal() => guardAsync(
    () => _post('/v1/membership/portal'),
    hint: 'HttpSubscriptionsRepository.openBillingPortal',
  );

  @override
  Future<Result<CancellationPreview, Failure>> previewCancellation() =>
      guardAsync(() async {
        final json = await _get('/v1/membership/cancel-info');
        final me = MeDto.fromJson(await _me());
        List<MembershipBenefit> benefits(String key) =>
            (json[key] as List<dynamic>? ?? const [])
                .map(
                  (e) => MembershipBenefit.values
                      .where((b) => b.name == e)
                      .firstOrNull,
                )
                .whereType<MembershipBenefit>()
                .toList();
        final until =
            DateTime.tryParse(json['access_until'] as String? ?? '') ??
            me.memberUntil ??
            _clock();
        return CancellationPreview(
          accessUntil: until,
          kept: benefits('kept'),
          lost: benefits('lost'),
          unaffected: benefits('unaffected'),
        );
      }, hint: 'HttpSubscriptionsRepository.previewCancellation');

  /// `POST /v1/membership/cancel {reason?}`: sets `cancel_at_period_end`
  /// and keeps the paid year. Usually done at once; when the server's Stripe
  /// key cannot write, it answers with the Stripe page to finish in.
  @override
  Future<Result<Uri?, Failure>> cancel({CancelReason? reason}) =>
      guardAsync<Uri?>(
        () => _send(
          '/v1/membership/cancel',
          body: {if (reason != null) 'reason': _reasonKey(reason)},
        ),
        hint: 'HttpSubscriptionsRepository.cancel',
      );

  @override
  Future<Result<Uri?, Failure>> resumeMembership() => guardAsync<Uri?>(
    () => _send('/v1/membership/resume'),
    hint: 'HttpSubscriptionsRepository.resumeMembership',
  );

  @override
  Future<Result<Uri, Failure>> joinUrl() => guardAsync(
    () => _post('/v1/membership/join'),
    hint: 'HttpSubscriptionsRepository.joinUrl',
  );

  @override
  Future<Result<Unit, Failure>> joinClaudeWaitlist() => guardAsync(() async {
    await _send('/v1/claude/waitlist');
    return unit;
  }, hint: 'HttpSubscriptionsRepository.joinClaudeWaitlist');

  // ---- Claude accounts (S-6) ----

  /// Only ids that look like Stripe subscriptions go into a path.
  static final _accountId = RegExp(r'^sub_[A-Za-z0-9]{1,64}$');

  String _accountPath(String id, String action) {
    if (!_accountId.hasMatch(id)) {
      throw const FormatException('Bad account id');
    }
    return '/v1/claude/seats/$id/$action';
  }

  @override
  Future<Result<ClaudeAccounts, Failure>> getClaudeAccounts() => guardAsync(
    // `not_member`: no accounts, and the band says why none can be added,
    // the same answer the web gives a visitor.
    () async => ClaudeAccountsDto.fromJson(
      await _orIfNotMember(
        () => _get('/v1/claude/seats'),
        const <String, dynamic>{
          'seats': <Object>[],
          'can_add': false,
          'add_blocked': 'not_member',
        },
      ),
    ),
    hint: 'HttpSubscriptionsRepository.getClaudeAccounts',
  );

  @override
  Future<Result<Uri, Failure>> addClaudeAccount(ClaudeTier tier) =>
      guardAsync(() async {
        final response = await _api.post<dynamic>(
          '/v1/claude/seats',
          data: {'tier': ClaudeAccountsDto.tierKey(tier)},
          options: Options(
            headers: {'Idempotency-Key': '${_clock().microsecondsSinceEpoch}'},
          ),
        );
        final url = _map(response)['checkout_url'];
        final uri = url is String ? Uri.tryParse(url) : null;
        if (uri == null || uri.scheme != 'https') {
          throw const FormatException('Missing checkout_url');
        }
        return withSeatsTier(uri, tier);
      }, hint: 'HttpSubscriptionsRepository.addClaudeAccount');

  /// The claude-seats page preselects the tier from `?tier=` (M-19). The
  /// server already adds it; an older server did not, so the app makes
  /// sure the member lands on the tier they chose. Other pages (a Stripe
  /// address, say) are left as they are.
  static Uri withSeatsTier(Uri uri, ClaudeTier tier) {
    if (uri.host != seatsHost || uri.queryParameters.containsKey('tier')) {
      return uri;
    }
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        'tier': ClaudeAccountsDto.tierKey(tier),
      },
    );
  }

  static const seatsHost = 'claude.multitecua.com';

  @override
  Future<Result<Uri?, Failure>> cancelClaudeAccount(String id) =>
      guardAsync<Uri?>(
        () => _send(_accountPath(id, 'cancel')),
        hint: 'HttpSubscriptionsRepository.cancelClaudeAccount',
      );

  @override
  Future<Result<Uri?, Failure>> resumeClaudeAccount(String id) =>
      guardAsync<Uri?>(
        () => _send(_accountPath(id, 'resume')),
        hint: 'HttpSubscriptionsRepository.resumeClaudeAccount',
      );

  @override
  Future<Result<Uri, Failure>> claudeAccountPortal(String id) => guardAsync(
    () => _post(_accountPath(id, 'portal')),
    hint: 'HttpSubscriptionsRepository.claudeAccountPortal',
  );
}
