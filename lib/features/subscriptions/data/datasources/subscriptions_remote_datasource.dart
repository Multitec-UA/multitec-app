import 'package:dio/dio.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/cancel_info_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// Talks to the planned `mt-app-api` (see docs/redesign/research/04, 5.4).
/// Nothing here creates data on GET; mutations are POST with an idempotency
/// key. Answers come back as DTOs; errors are thrown.
class SubscriptionsRemoteDataSource {
  SubscriptionsRemoteDataSource(
    this._api,
    this._clock, {
    ServerFeatures? features,
    Options? readOptions,
  }) : _features = features,
       _readOptions = readOptions;

  final NetworkService _api;
  final Clock _clock;
  final ServerFeatures? _features;

  /// Sent with every GET. The app passes the "network only" options here:
  /// the fee, the seats and what the member may do are read again after each
  /// write, and an old answer shown as the current one would say the write
  /// did nothing. A read that fails must fail.
  final Options? _readOptions;

  /// True for the api host's `403 {"code": "not_member"}`.
  static bool isNotMember(Object error) {
    if (error is! DioException) return false;
    final r = error.response;
    final body = r?.data;
    return r?.statusCode == 403 && body is Map && body['code'] == 'not_member';
  }

  Map<String, dynamic> _map(Response<dynamic> response) {
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('Expected a JSON object');
  }

  Future<Map<String, dynamic>> _get(String path) async =>
      _map(await _api.get<dynamic>(path, options: _readOptions));

  Future<Response<dynamic>> _write(String path, Map<String, dynamic>? body) =>
      _api.post<dynamic>(
        path,
        // Always a JSON body, so every write is `application/json`: the
        // server refuses cross-site form posts (R2-security 1).
        data: body ?? const <String, dynamic>{},
        options: Options(
          headers: {'Idempotency-Key': '${_clock().microsecondsSinceEpoch}'},
        ),
      );

  /// A write that is usually done at once; see [RedirectDto].
  Future<RedirectDto> _send(String path, {Map<String, dynamic>? body}) async =>
      RedirectDto.fromData((await _write(path, body)).data);

  /// A write that answers with a page to open.
  Future<PageUrlDto> _page(String path) async =>
      PageUrlDto.fromJson(_map(await _write(path, null)));

  /// `/v1/me`, which also says which actions the server can do.
  ///
  /// On api.multitecua.com (the phone) an account that is in no member feed
  /// and not on the board list gets `403 {"code": "not_member"}` on every
  /// personal path (server README, audit R2 security 3). That refusal is
  /// thrown like any other ([isNotMember] recognises it) and switches no
  /// feature on.
  Future<MeDto> getMe() async {
    final json = await _get('/v1/me');
    _features?.updateFromJson(json['features']);
    return MeDto.fromJson(json);
  }

  /// `GET /v1/membership`, for members.
  Future<MembershipDto> getMembership() async =>
      MembershipDto.fromJson(await _get('/v1/membership'));

  /// `GET /v1/membership/application`, for visitors.
  Future<MembershipApplicationDto> getMembershipApplication() async =>
      MembershipApplicationDto.fromJson(
        await _get('/v1/membership/application'),
      );

  Future<CancelInfoDto> getCancelInfo() async =>
      CancelInfoDto.fromJson(await _get('/v1/membership/cancel-info'));

  Future<PageUrlDto> startRenewal() => _page('/v1/membership/renew');

  Future<PageUrlDto> openBillingPortal() => _page('/v1/membership/portal');

  Future<PageUrlDto> join() => _page('/v1/membership/join');

  /// `POST /v1/membership/cancel {reason?}`: sets `cancel_at_period_end`
  /// and keeps the paid year. Usually done at once; when the server's Stripe
  /// key cannot write, it answers with the Stripe page to finish in.
  Future<RedirectDto> cancelMembership({CancelReason? reason}) => _send(
    '/v1/membership/cancel',
    body: {if (reason != null) 'reason': _reasonKey(reason)},
  );

  Future<RedirectDto> resumeMembership() => _send('/v1/membership/resume');

  Future<RedirectDto> joinClaudeWaitlist() => _send('/v1/claude/waitlist');

  String _reasonKey(CancelReason r) => switch (r) {
    CancelReason.finishedStudies => 'finished_studies',
    CancelReason.notUsing => 'not_using',
    CancelReason.other => 'other',
  };

  // ---- Claude accounts (S-6) ----

  /// Only ids that look like Stripe subscriptions go into a path.
  static final _accountId = RegExp(r'^sub_[A-Za-z0-9]{1,64}$');

  String _accountPath(String id, String action) {
    if (!_accountId.hasMatch(id)) {
      throw const FormatException('Bad account id');
    }
    return '/v1/claude/seats/$id/$action';
  }

  Future<ClaudeAccountsDto> getClaudeAccounts() async =>
      ClaudeAccountsDto.fromJson(await _get('/v1/claude/seats'));

  Future<CheckoutDto> addClaudeAccount(ClaudeTier tier) async =>
      CheckoutDto.fromJson(
        _map(await _write('/v1/claude/seats', {'tier': claudeTierKey(tier)})),
      );

  /// The path is checked before anything is sent.
  Future<RedirectDto> cancelClaudeAccount(String id) async =>
      _send(_accountPath(id, 'cancel'));

  Future<RedirectDto> resumeClaudeAccount(String id) async =>
      _send(_accountPath(id, 'resume'));

  Future<PageUrlDto> claudeAccountPortal(String id) async =>
      _page(_accountPath(id, 'portal'));
}
