import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';

/// Canonical text of any repository answer, identical across old/new trees.
String d(Object? v) {
  if (v is Success) return 'OK ${d(v.success)}';
  if (v is Error) return 'ERR ${d(v.error)}';
  if (v is Failure) {
    return '${v.runtimeType}(${v.code})';
  }
  if (v is List) return '[${v.map(d).join(', ')}]';
  if (v is Map) {
    return '{${v.entries.map((e) => '${d(e.key)}: ${d(e.value)}').join(', ')}}';
  }
  if (v is MemberProfile) {
    return 'MemberProfile(${v.firstName}|${v.role}|${v.emailDomain}|'
        '${v.memberNumber}|${v.fullName}|${v.photoUrl}|${v.changePhotoUrl})';
  }
  if (v is ClaudeAccounts) {
    return 'ClaudeAccounts(${d(v.accounts)}|${v.monthTotalCents}|'
        '${d(v.upcoming)}|${d(v.tiers)}|${v.canAdd}|${v.addBlocked}|'
        '${v.addFreesOn}|${d(v.nextWorkspace)}|${d(v.firstCharge)}|'
        '${v.capacityFree}|${v.capacityTotal}|${v.currency})';
  }
  if (v is ClaudeAccount) {
    return 'Acc(${v.id}|${v.tier}|${v.state}|${d(v.workspace)}|'
        '${v.priceCents}|${v.currency}|${v.nextChargeDate}|'
        '${v.nextChargeCents}|${v.accessUntil}|${v.paymentFailedAt}|'
        '${v.amountDueCents}|${v.cardBrand}|${v.cardLast4}|${v.canCancel}|'
        '${v.canResume})';
  }
  if (v is ClaudeWorkspace) return 'WS(${v.key}|${v.name}|${v.chargeDay})';
  if (v is ClaudeUpcomingCharge) {
    return 'Up(${v.accountId}|${v.date}|${v.amountCents}|${v.due})';
  }
  if (v is ClaudeTierOffer) {
    return 'Offer(${v.tier}|${v.priceCents}|${v.usage}|'
        '${v.listPriceCents}|${v.available})';
  }
  if (v is ClaudeFirstCharge) {
    return 'First(${v.amountCents}|${v.days}|${v.anchor}|${v.freeStart})';
  }
  if (v is AppNotification) {
    return 'N(${v.id}|${v.kind}|${v.title}|${v.detail}|${v.at}|${v.unread})';
  }
  if (v is PendingApproval) {
    return 'PA(${v.id}|${v.firstName}|${v.paidHoursAgo}|${v.hoursLeft})';
  }
  if (v is ServiceHealth) return 'SH(${v.name}|${v.ok})';
  if (v is ServiceHighlights) {
    return 'HL(${v.libraryBooks}|${v.discordOnline}|${v.driveNewDocs})';
  }
  return '$v';
}

/// One scripted answer: data, or an HTTP error with [status] and [data].
class Answer {
  const Answer(this.data, {this.status = 200});
  final Object? data;
  final int status;
}

class FakeApi extends NetworkService {
  FakeApi(this.routes) : super(baseUrl: 'http://probe.invalid');
  final Map<String, Answer> routes;
  final log = <String>[];

  Future<Response<T>> _answer<T>(String path) async {
    final a = routes[path] ?? const Answer({'code': 'no_route'}, status: 404);
    final r = Response<T>(
      data: a.data as T,
      statusCode: a.status,
      requestOptions: RequestOptions(path: path),
    );
    if (a.status >= 400) {
      throw DioException.badResponse(
        statusCode: a.status,
        requestOptions: r.requestOptions,
        response: r,
      );
    }
    return r;
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    log.add('GET $path q=$queryParameters h=${options?.headers}');
    return _answer<T>(path);
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    log.add(
      'POST $path q=$queryParameters body=${jsonEncode(data)} '
      'h=${options?.headers}',
    );
    return _answer<T>(path);
  }
}
